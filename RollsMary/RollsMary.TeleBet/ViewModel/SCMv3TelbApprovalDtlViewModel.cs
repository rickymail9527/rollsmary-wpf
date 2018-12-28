using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.ObjectModel;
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
                    _ApproveCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnApproveData(param, "Telebet"));
                }
                return _ApproveCommand;
            }
        }

        private ICommand _BPlayApproveCommand;
        public ICommand BPlayApproveCommand {
            get {
                if (_BPlayApproveCommand == null) {
                    _BPlayApproveCommand = new RelayCommand<GetTelebetTranFundInRequestResult>((param) => OnApproveData(param, "TelebetB"));
                }
                return _BPlayApproveCommand;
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
            Run_ResetCommand();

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
            // Current request record.
            IsBusy = true;
            GetTelebetTranFundInRequestRt _rt = new GetTelebetTranFundInRequestRt();
            _rt.pCompNo = LoginInfo.wCompNo;
            _rt.pCageCodeIn = LoginInfo.wCageCodeIn;

            GetTelebetTranFundInRequestRp _rp = await _repository.GetTelebetTranFundInRequestAsync(_rt);
            if (_rp.msg == "OK") {
                await Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                    if (_rp.wRecordCount > 0) {
                        TelebetTranFundInRequestResult = new ObservableCollection<GetTelebetTranFundInRequestResult>(_rp.wLst);
                    } else {
                        if (TelebetTranFundInRequestResult != null) {
                            TelebetTranFundInRequestResult.Clear();
                        }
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
            //__TelbOption = TelbOption.Reserve;
            //try {
            //    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);
            //    if (base.UpdateUserRid == null || base.UpdateUserRid == 0) _Result.wIsReserved = "N";


            //} catch (Exception _ex) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            //    _Result.wIsReserved = "N";
            //}
        }

        private void OnRejectData(GetTelebetTranFundInRequestResult _Result) {
            __TelbOption = TelbOption.Reject;
            try {
                Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result }, ViewModelCode.SCMV3TELBAPPROVALDTL);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnApproveData(GetTelebetTranFundInRequestResult _Result, string pFlowCd) {
            if (_Result.CustStatus == 'A') {

                if (pFlowCd == "Telebet") {
                    __TelbOption = TelbOption.APlayBuyChip;
                } else {
                    __TelbOption = TelbOption.BPlayBuyChip;
                }
                try {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFlowCd = pFlowCd }, ViewModelCode.SCMV3TELBAPPROVALDTL);

                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.txtMsgCustStatusTerminated);
            }
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //GetCustomerTelebetTran_TelebetResult _Result = new GetCustomerTelebetTran_TelebetResult();
            //GetCustomerTelebetReservation_TelebetResult _reserveRollingResult = new GetCustomerTelebetReservation_TelebetResult();

            //long _telebetLogRid = 0;
            //if (pParam is Model.TelebetCustLogDtlModel) {
            //    //Popup Telphone number
            //    CreatePopup(typeof(View.Popup.PopupTelebetCustLogDtlView), ViewModelCode.TELEBETCUSTLOGDTL, pParam);
            //} else {
            //    if (pParam.bData is GetCustomerTelebetTran_TelebetResult) {
            //        _Result = (GetCustomerTelebetTran_TelebetResult)pParam.bData;
            //        _telebetLogRid = _Result.RowID ?? 0;
            //    } else if (pParam.bData is GetCustomerTelebetReservation_TelebetResult) {
            //        _reserveRollingResult = (GetCustomerTelebetReservation_TelebetResult)pParam.bData;
            //        _telebetLogRid = _reserveRollingResult.RowID;
            //    }



            //    if (__TelbOption == TelbOption.RejectReserveRolling) {
            //        if (_reserveRollingResult != null) {
            //            _repository.RejectReserveRolling(
            //                            new RejectReserveRollingRt() {
            //                                pCustomerID = _reserveRollingResult.wTelbCustomerID,
            //                                pRolling = _reserveRollingResult.wRolling,
            //                                pCurrCode = _reserveRollingResult.wTelbCurrCode,
            //                                pActivationDt = _reserveRollingResult.wActivationDt,
            //                                pCompNo = LoginInfo.wCompNo,
            //                                pCageCodeIn = LoginInfo.wCageCodeIn,
            //                                pTelSMS = _reserveRollingResult.wTelSMS,
            //                                pRowID = _reserveRollingResult.RowID,
            //                                pRequestStatus = 'F',

            //                            });
            //            Run_ResetCommand();
            //        }
            //    } else if (__TelbOption == TelbOption.Reserve) {
            //        SetCustomerTelebetLogRp _SetCustomerTelebetLogRp = new TelebetService.SetCustomerTelebetLogRp();
            //        _SetCustomerTelebetLogRp = _repository.SetCustomerTelebetLog(new SetCustomerTelebetLogRt {
            //            pCompNo = LoginInfo.wCompNo,
            //            pTelebetRid = _telebetLogRid,
            //            pUpdBy = base.UpdateUserRid ?? 0

            //        });
            //        Run_ResetCommand();

            //    } else {
            //        if (string.IsNullOrEmpty(_Result.wExtNo)) {
            //            _repository.UpdateTelebetExtNo(
            //                        new UpdateTelebetExtNoRt {
            //                            pTelbCustId = _Result.wTelbCustomerID,
            //                            pRollTranID = _Result.wRollTranID,
            //                            pCompNo = LoginInfo.wCompNo,
            //                            pCageCodeIn = LoginInfo.wCageCodeIn,
            //                            pTelSMS = _Result.wTelSMS,
            //                            pUpdBy = __TelbOption == TelbOption.Reject ? 0 : base.UpdateUserRid ?? 0
            //                        });

            //            ShowMessage(DialogType.Information, Lang.glabal_msgRetryPhoneMapping);
            //            LoadData();
            //        } else if (_Result.wSessionID <= 0) {
            //            _repository.CallPreFundInRequest(
            //                        new CallPreFundInRequestRt {
            //                            pTelbCustId = _Result.wTelbCustomerID,
            //                            pCompNo = LoginInfo.wCompNo,
            //                            pCageCodeIn = LoginInfo.wCageCodeIn,
            //                            pRequestID = _Result.RowID ?? 0,
            //                            pRolling = _Result.wRolling ?? 0,
            //                            pCurrCode = _Result.wTelbCurrCode,
            //                            pExtNo = _Result.wExtNo,
            //                            pTel = _Result.wTelSMS,
            //                            pUpdBy = base.UpdateUserRid ?? 0,
            //                            pReservationRid = _Result.wReservationRid,
            //                            pIsVoiceCall = _Result.wIsVoiceCall
            //                        });

            //            ShowMessage(DialogType.Information, Lang.msgSystemBusy);
            //            LoadData();
            //        } else {
            //            LockCustomerTelebetRequestRp _lockCustomerTelebetRequestRp = new LockCustomerTelebetRequestRp();
            //            _lockCustomerTelebetRequestRp = _repository.LockCustomerTelebetRequest(new LockCustomerTelebetRequestRt {
            //                pCompNo = LoginInfo.wCompNo,
            //                pTelebetRid = _telebetLogRid,
            //                pUpdBy = base.UpdateUserRid ?? 0,
            //                pReservedBy = __TelbOption == TelbOption.Reject ? 0 : base.UpdateUserRid ?? 0
            //            });
            //            if (_lockCustomerTelebetRequestRp.pResult) {
            //                if (__TelbOption == TelbOption.Reject) {
            //                    if (_Result.wInProgress == 'N') {
            //                        long? _SessionID = _Result.wSessionID;
            //                        _repository.UpdateTelbStatus(
            //                            new UpdateTelbStatusRt {
            //                                pCompNo = LoginInfo.wCompNo,
            //                                pCageCodeIn = LoginInfo.wCageCodeIn,
            //                                pLogType = _Result.wType,
            //                                pTelebetRid = _Result.RowID ?? 0,
            //                                pOperateType = "CAGE",
            //                                pTelbCustId = _Result.wTelbCustomerID,
            //                                pSessionID = _Result.wSessionID,
            //                                pRollTranID = _Result.wRollTranID,
            //                                pRolling = _Result.wRolling,
            //                                pRtnStatus = 'F',
            //                                pRtnResponse = "",
            //                                pUpdBy = base.UpdateUserRid ?? 0,
            //                                pCurrCode = _Result.wTelbCurrCode,
            //                                pExtNo = _Result.wExtNo,
            //                                pTelSMS = _Result.wTelSMS,
            //                                pIsVoiceCall = _Result.wIsVoiceCall//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
            //                            });
            //                        Run_ResetCommand();
            //                    } else {
            //                        ShowMessage(DialogType.Error, Lang.msgRequestInProgress);
            //                    }
            //                } else if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip || __TelbOption == TelbOption.GroupMarker) {
            //                    CallFundInReadyFastStartRp _fastStartRp = new CallFundInReadyFastStartRp();

            //                    if ((_Result.wType == "BUYCHIP" || _Result.wType == "ADDCAPITAL") && _Result.wRolling > 0) {
            //                        _fastStartRp = _repository.CallFundInReadyFastStart(
            //                            new CallFundInReadyFastStartRt {
            //                                pTelbCustId = _Result.wTelbCustomerID,
            //                                pRollTranID = _Result.wRollTranID ?? -1,
            //                                pRtnStatus = 'S',
            //                                pRolling = _Result.wRolling ?? 0,
            //                                pRequestID = _Result.RowID ?? 0,
            //                                pCurrCode = _Result.wTelbCurrCode,
            //                                pUpdBy = base.UpdateUserRid ?? 0
            //                            });
            //                        if (_fastStartRp.pRtnCode != "0001") {
            //                            ShowMessage(DialogType.Information, Lang.msgSystemBusy);
            //                            LoadData();
            //                            return;
            //                        }

            //                    } else if (_Result.wType == "BUYCHIPONCE" && _Result.wRolling > 0) {
            //                        _repository.CallPreFundInFastStart(
            //                            new CallPreFundInFastStartRt {
            //                                pTelbCustId = _Result.wTelbCustomerID,
            //                                pCompNo = LoginInfo.wCompNo,
            //                                pCageCodeIn = LoginInfo.wCageCodeIn,
            //                                pRequestID = _Result.RowID ?? 0,
            //                                pRolling = _Result.wRolling ?? 0,
            //                                pCurrCode = _Result.wTelbCurrCode,
            //                                pExtNo = _Result.wExtNo,
            //                                pTel = _Result.wTelSMS,
            //                                pSessionID = _Result.wSessionID ?? -1
            //                            });
            //                    }

            //                    if (__TelbOption == TelbOption.GroupMarker) {
            //                        CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.GroupMarkerInfoView", "GROUP_MARKER_INFO", new TelebetGroupMarkerModel {
            //                            bFlowCd = "TelbGroupMarker",
            //                            bAgentCodeIn = _Result.wAgentCodeIn,
            //                            pTelebetSessionID = _Result.wSessionID ?? 0,
            //                            pTelebetRid = _Result.RowID ?? 0,
            //                            pTelbType = _Result.wType,
            //                            pTelbCustomerID = _Result.wCustomerID,
            //                            pExtNo = _Result.wExtNo,
            //                            pCreditType = _Result.wTelbCreditType,
            //                            pAmount = _Result.wRolling ?? 0
            //                        }, true, ActionType.NONE, false);
            //                    } else {
            //                        CreateFlowPopup(
            //                        typeof(View.TelbEmptyPageView).Module.Name,
            //                        typeof(View.TelbEmptyPageView).FullName,
            //                        ViewModelCode.SCMV3TELBAPPROVALDTL,
            //                        new FlowModel() {
            //                            bFlowCd = pParam.bFlowCd,
            //                            pTelebetRowID = _Result.RowID ?? 0,
            //                            pTelbSessionID = (_Result.wSessionID < 0 ? "T" : "") + Math.Abs(_Result.wSessionID ?? 1).ToString() + "_" + _Result.RowID.ToString(),
            //                            pSessionID = _Result.wSessionID ?? 0,
            //                            bActionType = ActionType.NONE,
            //                            pCapitalType = _Result.wCapitalType,
            //                            pCapLimit = _Result.wCapLimit ?? 'N',
            //                            pTelbCreditType = _Result.wTelbCreditType,
            //                            pTelbNotifyAgent = _Result.wTelbNotifyAgent,
            //                            pBPlayRollSource = _Result.wRollSource
            //                        },
            //                        new ModelBase() { }, ActionType.NONE
            //                     );
            //                    }
            //                }
            //                LoadData();
            //            } else {
            //                if (_Result.wUpdby != base.UpdateUserRid) {
            //                    ShowMessage(DialogType.Error, Lang.msgDifferentUpdBy);
            //                } else {
            //                    ShowMessage(DialogType.Error, Lang.msgRequestInProgress);
            //                }
            //            }
            //        }

            //    }
            //}
            if (pParam.bData is GetTelebetTranFundInRequestResult) {

                //if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip) {
                //    var _tel = pParam.bData as GetTelebetTranFundInRequestResult;
                //    var _rp = await _repository.GetTelebetTranFundInRequestByRowIDAsync(new GetTelebetTranFundInRequestByRowIDRt { pTelebetTranDtlRowID = _tel.RowID });
                //    if (_rp.msg == "OK") {
                //        if (_rp.wLst.Length > 0) {
                //            CreateFlowPopup(
                //                typeof(View.SCMv3TelbApprovalInfoView).Module.Name,
                //                typeof(View.SCMv3TelbApprovalInfoView).FullName,
                //                ViewModelCode.SCMV3TELBAPPROVALINFO,
                //                new FlowModel() {
                //                    bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "SCMv3_APlay" : "SCMv3_BPlay",
                //                    pTelebetTranDtlRowID = _tel.RowID,
                //                    pAgentCodeIn = "",
                //                    bCompNo = LoginInfo.wCompNo,
                //                    bCageCodeIn = LoginInfo.wCageCodeIn,
                //                    bActionType = (!string.IsNullOrWhiteSpace(_rp.wLst[0].ActionType)|| !string.IsNullOrWhiteSpace(_rp.wLst[0].CapitalType))? ActionType.EDIT: ActionType.INSERT,
                //                    bData = _rp.wLst[0],
                //                    pCapitalType = _rp.wLst[0].CapitalType,
                //                    pCapLimit = _rp.wLst[0].CapLimit ?? Char.MinValue,
                //                    pRateType = _rp.wLst[0].RateType ?? Char.MinValue,
                //                    pBPlayRollSource = _rp.wLst[0].RollSource,
                //                    pBPlayRefNo = _rp.wLst[0].RefNo,
                //                    bType = _rp.wLst[0].ActionType
                //                },
                //            new Model.SCMv3TelbApprovalModel() {
                //                wTelebetTranDtlRowID = _tel.RowID,
                //                bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "SCMv3_APlay" : "SCMv3_BPlay",
                //                bData = _rp.wLst[0]
                //            }, ActionType.INSERT);
                //        } else {
                //            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                //        }

                //    } else {
                //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                //    }

                //}

                if (__TelbOption == TelbOption.APlayBuyChip || __TelbOption == TelbOption.BPlayBuyChip || __TelbOption == TelbOption.Reject) {
                    CallFundInComplete(pParam.bData as GetTelebetTranFundInRequestResult);
                }
            }
        }

        private async void CallFundInComplete(GetTelebetTranFundInRequestResult pData) {
            if (pData != null) {
                GetTelebetTranFundInRequestResult _requestResult = pData;

                //這裡隻是demo,需要傳參數的
                try {
                    IsBusy = true;
                    CallFundInCompleteRt __fundInCompleteRt = new CallFundInCompleteRt {
                        pAdmissionId = _requestResult.AdmissionID,
                        pExternalFundInOutId = _requestResult.RowID,
                        pFundInOutId = _requestResult.RefRID,
                        pIsApproved = __TelbOption == TelbOption.Reject ? false : true,
                        pMmemberLogin = _requestResult.TelbCustomerID,
                        pAmount = _requestResult.Amount
                    };
                    CallFundInCompleteRp _fundInCompleteRp = await _repository.CallFundInCompleteAsync(__fundInCompleteRt);
                    if (_fundInCompleteRp.msg == "OK") {
                        LoadData();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _fundInCompleteRp.msg);
                    }
                } finally {
                    IsBusy = false;
                }

            }
        }

        private void RegisterMessage() {
            //Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);

            //Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);
        }

        private void OnUpdateCustomerTelebetLogMessage(UpdateCustomerTelebetLogMessage pMessage) {
            LoadData();
        }
        #endregion
    }
}
