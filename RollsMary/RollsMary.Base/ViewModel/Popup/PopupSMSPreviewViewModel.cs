using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using RollsMary.SMS.SMSService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupSMSPreviewViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSMSPreviewViewModel>(TypeKey);
        }

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private SMS.ViewModel.SMSProcess smsDomainService = new SMS.ViewModel.SMSProcess();
        private bool __addHotlineScript = true;
        private string __SmsTemplateType = SMSTemplateType.SMS_MANUAL;
        private string __langStr = "HKG";
        private Int64 __ReferRid = 0;
        private string __action = string.Empty;
        private List<Share.Models.SMS.eSMSExten> __eSMSLst = new List<Share.Models.SMS.eSMSExten>();
        private List<Share.Models.SMS.eSMSMessage> __smsMsgLst = new List<Share.Models.SMS.eSMSMessage>();
        private GetSMSQueProcsByRowIDResult updatedPendingManualSMSXML;
        private const string DELETE_RESPONSE = "Removed";
        private SetSUNERPManualScheduleJsonRequest updatedPendingManualSMSJsonRequest;
        public SetSUNERPManualScheduleJsonRequest UpdatedPendingManualSMSJsonRequest {
            get { return updatedPendingManualSMSJsonRequest; }
            set {
                Set(() => UpdatedPendingManualSMSJsonRequest, ref updatedPendingManualSMSJsonRequest, value);
            }
        }
        public PopupSMSPreviewViewModel() {
            ModifyCommand = new RelayCommand<object>(OnModifyCommand);
            SendCommand = new RelayCommand(OnSendCommand);
            HoldCommand = new RelayCommand(OnHoldCommand);
            DontSendCommand = new RelayCommand(OnDontSendCommand);
            CancelCommand = new RelayCommand(OnCancelCommand);
            DeleteCommand = new RelayCommand(OnDeleteCommand);
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPSMSPREVIEW;
            ModuleTitle = Lang.txtPopupSMSPreview;
            this.TitleName = Lang.txtPopupSMSPreview;
            setTemplateMode();
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bRowID > 0) {
                IsEnabledScheduleSend = true;
                LoadData(ParamIn.bRowID);
            } else {
                IsEnabledScheduleSendCheckBox = true;
            }
            //營運手動SMS
            if (ParamIn.bFunctionCd == ViewModelCode.OPERATESMSENQUIRY) {
                __SmsTemplateType = SMSTemplateType.SMS_MANUAL_OPERATE;
                VisScheduleSend = Visibility.Collapsed;
            }
            base.Preload();

        }

        private async void LoadData(long pRowID) {
            IsBusy = true;
            GetSMSQueProcsByRowIDRt _rt = new GetSMSQueProcsByRowIDRt() {
                pRowID = pRowID
            };

            try {
                GetSMSQueProcsByRowIDRp rtn = await smsDomainService.GetSMSQueProcsByRowIDAsync(_rt);
                if (rtn.msg.Equals("OK")) {
                    updatedPendingManualSMSXML = rtn?.wResult;
                    if (updatedPendingManualSMSXML != null) {
                        string jsonRequestStr = updatedPendingManualSMSXML.JsonRequest;
                        if (string.IsNullOrEmpty(jsonRequestStr)) {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        } else {
                            VisDelete = Visibility.Visible;
                            UpdatedPendingManualSMSJsonRequest = JsonConvert.DeserializeObject<SetSUNERPManualScheduleJsonRequest>(jsonRequestStr);
                            if (UpdatedPendingManualSMSJsonRequest.pRecipientTelList != null && UpdatedPendingManualSMSJsonRequest.pRecipientTelList.Any())
                                wExtraNumber = string.Join(",", UpdatedPendingManualSMSJsonRequest.pRecipientTelList);
                            wMessage = UpdatedPendingManualSMSJsonRequest.pMessage;
                            wRemark = UpdatedPendingManualSMSJsonRequest.pRemark;
                            ActionDT = rtn?.wResult.ActionDT;
                            if (ActionDT != null) {
                                RaisePropertyChanged("ActionDate");
                                RaisePropertyChanged("ActionTime");
                            }

                            if (UpdatedPendingManualSMSJsonRequest.pRecipientAgentList != null && UpdatedPendingManualSMSJsonRequest.pRecipientAgentList.Any()) {
                                GetAgentListByAgentCodeInsRp agentListRp = await __repository.GetAgentListByAgentCodeInsAsync(new GetAgentListByAgentCodeInsRt() {
                                    pAgentCodeIns = string.Join("|", UpdatedPendingManualSMSJsonRequest.pRecipientAgentList)
                                });
                                if (agentListRp.wLst != null && agentListRp.wLst.Any()) {
                                    UcAgentListVM.AgentList = new System.Collections.ObjectModel.ObservableCollection<GetAgentByAgentCodeResult>();
                                    foreach (var agent in agentListRp.wLst) {
                                        UcAgentListVM.AgentList.Add(new GetAgentByAgentCodeResult() { wAgentCodeIn = agent.AgentCodeIn, wAgentCode = agent.AgentCode, wCName = agent.AgentCName });
                                    }
                                }
                            }
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0}{1}{2}", Lang.global_msgError, Environment.NewLine, rtn.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            SendSMS();
        }
        private UcAgentListViewModel _UcAgentListVM;
        public UcAgentListViewModel UcAgentListVM {
            get {
                if (_UcAgentListVM == null) {
                    _UcAgentListVM = new UcAgentListViewModel() { };
                }
                return _UcAgentListVM;
            }
        }

        #region getter and setter

        private string _wExtraNumber = "";
        public string wExtraNumber { get { return _wExtraNumber; } set { Set(() => wExtraNumber, ref _wExtraNumber, value); } }

        private string _wMessage = "";
        public string wMessage { get { return _wMessage; } set { Set(() => wMessage, ref _wMessage, value); } }

        private string _wRemark = "";
        public string wRemark { get { return _wRemark; } set { Set(() => wRemark, ref _wRemark, value); } }

        private bool _IsSendEnable = true;
        public bool IsSendEnable { get { return _IsSendEnable; } set { Set(() => IsSendEnable, ref _IsSendEnable, value); } }

        private bool _IsHoldEnable = true;
        public bool IsHoldEnable { get { return _IsHoldEnable; } set { Set(() => IsHoldEnable, ref _IsHoldEnable, value); } }

        private Visibility _VisHold = Visibility.Visible;
        public Visibility VisHold { get { return _VisHold; } set { Set(() => VisHold, ref _VisHold, value); } }

        private bool _IsEnabledScheduleSend = false;
        public bool IsEnabledScheduleSend { get { return _IsEnabledScheduleSend; } set { Set(() => IsEnabledScheduleSend, ref _IsEnabledScheduleSend, value); RaisePropertyChanged("IsEnabledScheduleSend"); } }

        private Visibility _VisScheduleSend = Visibility.Visible;
        public Visibility VisScheduleSend { get { return _VisScheduleSend; } set { Set(() => VisScheduleSend, ref _VisScheduleSend, value); } }

        public DateTime? ActionDT;

        public DateTime? ActionDate {
            get { return ActionDT; }
            set {
                if (value == null) {
                    Set(() => ActionDate, ref ActionDT, value);
                    RaisePropertyChanged("ActionDate");
                    return;
                }
                Set(() => ActionDate, ref ActionDT, ((DateTime)value).Date + (ActionDT == null ? ((DateTime)value).TimeOfDay : ((DateTime)ActionDT).TimeOfDay));
            }
        }

        public DateTime? ActionTime {
            get { return ActionDT; }
            set {
                if (value == null) {
                    Set(() => ActionTime, ref ActionDT, value);
                    return;
                }

                if (ActionDT == null) {
                    ActionDate = DateTime.Today;
                }

                Set(() => ActionTime, ref ActionDT, ((DateTime)ActionDT).Date + ((DateTime)value).TimeOfDay);
            }
        }

        private string __timeFormat = "Custom";
        public string TimeFormat {
            get { return __timeFormat; }
            set {
                Set(() => TimeFormat, ref __timeFormat, value);
            }
        }

        private string __timeFormatString = "HH:mm";
        public string TimeFormatString {
            get { return __timeFormatString; }
            set {
                Set(() => TimeFormatString, ref __timeFormatString, value);
            }
        }
        private string _ActionTimeText;
        public string ActionTimeText {
            get {
                return _ActionTimeText;
            }
            set {
                Set(() => ActionTimeText, ref _ActionTimeText, value);
                //if (string.IsNullOrEmpty(wChangeText) && wChangeText.Length == 3 && wChangeText.LastIndexOf(":") == 2) {
                //    DateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
                //}
            }
        }
        private bool _IsEnabledScheduleSendCheckBox;
        public bool IsEnabledScheduleSendCheckBox { get { return _IsEnabledScheduleSendCheckBox; } set { Set(() => IsEnabledScheduleSendCheckBox, ref _IsEnabledScheduleSendCheckBox, value); } }

        private Visibility _VisDelete = Visibility.Collapsed;
        public Visibility VisDelete { get { return _VisDelete; } set { Set(() => VisDelete, ref _VisDelete, value); } }
        #endregion

        //commands
        #region "commands"
        public ICommand ModifyCommand { get; set; }
        public ICommand SendCommand { get; set; }
        public ICommand HoldCommand { get; set; }
        public ICommand DontSendCommand { get; set; }
        public ICommand CancelCommand { get; set; }
        public ICommand DeleteCommand { get; set; }
        #endregion "commands"

        //functions
        #region "functions"
        private void OnModifyCommand(object obj) {
            Button tb = obj as Button;
            wRemark = tb.Content + wRemark;
        }
        private void OnSendCommand() {
            HoldData("Send");
        }
        private void OnHoldCommand() {
            HoldData("Hold");
        }
        private void OnDontSendCommand() {
            HoldData("DontSend");
        }

        private void OnCancelCommand() {
            base.PopupClose();
        }

        private void OnDeleteCommand() {
            DeleteSMS();
        }

        public void setTemplateMode() {
            if (__SmsTemplateType == SMSTemplateType.SMS_MANUAL || __SmsTemplateType == SMSTemplateType.SMS_MANUAL_OPERATE || __SmsTemplateType == SMSTemplateType.SMS_EXP) {
                __addHotlineScript = false;
            }
            // 營運 no need to add
            else if (__SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_OPEN || __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_OPENCONT ||
                    __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_CLOSE || __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_CLOSECONT ||
                    __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU || __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL ||
                    __SmsTemplateType == SMSTemplateType.SMS_OPERATE_RM_UPRATIO) {
                __addHotlineScript = false;
            } else {
                _UcAgentListVM.UcAgentVM.wIsEnabled = false;
            }
            if (__SmsTemplateType != SMSTemplateType.SMS_IOURTN) {
                VisHold = Visibility.Collapsed;
            }
        }

        private void HoldData(string type) {
            if (type == "Send") __action = "Q";
            if (type == "Hold") __action = "H";
            if (type == "DontSend") __action = "C";

            if (!__SmsTemplateType.ToString().StartsWith("SMS_OPERATE_") && (!UcAgentListVM.AgentList.Any() && string.IsNullOrEmpty(wExtraNumber))) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentNotFound);
            } else if (string.IsNullOrEmpty(wMessage)) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
            } else if (__SmsTemplateType == SMSTemplateType.SMS_TABLEROLL && (wMessage.Contains(Lang.txtIOUReturn))) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoNoCombineMessage);
            } else {
                IsBusy = true;
                IsSendEnable = IsHoldEnable = false;
                Check_ActionCodeProcess("UPDATE", new ModelBase() { });
                IsSendEnable = IsHoldEnable = true;
                IsBusy = false;
            }
        }
        private string GetSMSRemark() {
            if (!string.IsNullOrEmpty(wRemark)) {
                return Environment.NewLine + "[" + wRemark + "]";
            }
            return string.Empty;
        }

        private string appendHotlineScript(string smsSingleRoom, string langCode) {
            string _rtn = "";
            if (__addHotlineScript) {
                if (smsSingleRoom == "Y") {
                    _rtn = Environment.NewLine + Lang.txtSMSPressReplyHotline.Replace("<wTel>", LoginInfo.wTel);
                } else {
                    _rtn = Environment.NewLine + Lang.txtSMSPressReply;
                }
            }
            return _rtn;
        }

        private bool ValidateBeforeSendSMS() {
            if (!UcAgentListVM.AgentList.Any() && string.IsNullOrEmpty(wExtraNumber)) {
                ShowMessage(DialogType.Error, Lang.txtManuaSMSSendMissingRecipients);
                return false;
            } else if (string.IsNullOrEmpty(wMessage)) {
                ShowMessage(DialogType.Error, Lang.txtManuaSMSSendMissingMessage);
                return false;
            } else if (IsEnabledScheduleSend) {
                if (ActionDT == null) {
                    ShowMessage(DialogType.Error, Lang.txtManualScheduleSMSSendMissingDate);
                    return false;
                } else {
                    DateTime currentTime = DateTime.Now;
                    if (DateTime.Compare(ActionDT.Value, currentTime) <= 0) {
                        ShowMessage(DialogType.Error, Lang.txtManualScheduleSMSSendDateNotFuture);
                        return false;
                    }
                }
            }
            return true;
        }
        private async void SendSMS() {
            if (ValidateBeforeSendSMS()) {
                string[] wAgentLst = null;
                string[] extraNumberLst = null;
                if (UcAgentListVM.AgentList.Any()) {
                    wAgentLst = UcAgentListVM.AgentList.Select(e => e.wAgentCodeIn).ToArray();
                }
                if (!string.IsNullOrEmpty(wExtraNumber)) {
                    extraNumberLst = wExtraNumber.Split(',');
                }

                if (__SmsTemplateType == SMSTemplateType.SMS_MANUAL_OPERATE || !IsEnabledScheduleSend) {
                    IsBusy = true;
                    string _sendGrp = string.Empty;
                    string _smsStatus = string.Empty;
                    string _smsStatusBase = string.Empty;
                    string _smsMessage = string.Empty;
                    long? _pUpdateUserRid = base.UpdateUserRid ?? 0;
                    char? _smsSingleRoom = 'N';
                    _smsMessage = wMessage;
                    _smsStatusBase = _smsStatus = __action;
                    List<Share.Models.SMS.eSMSTelDtl> _agentTelList = new List<Share.Models.SMS.eSMSTelDtl>();
                    if (wAgentLst.Any()) {
                        GetUsrSMSTel_BASERt _usrTelRt = new GetUsrSMSTel_BASERt();
                        GetUsrSMSTel_BASERp _usrTelRp = new GetUsrSMSTel_BASERp();
                        foreach (string _agentCodeIn in wAgentLst) {
                            _usrTelRt = new GetUsrSMSTel_BASERt() { pAgentCodeIn = _agentCodeIn, pCustomerRid = 0, pSMSType = SMSTemplateType.SMS_STORE.ToString(), pType = "AGENT", pUserLineGrp = "" };
                            _usrTelRp = __repository.GetUsrSMSTel_BASE(_usrTelRt);
                            if (_usrTelRp.wRecordCount > 0) {
                                foreach (GetUsrSMSTel_BASEResult _telRecord in _usrTelRp.wLst) {
                                    _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = _telRecord.wTel, wAgentCodeIn = _telRecord.wAgentCodeIn });
                                    //_SMSTelDtl.Add(new eSMSTelDtl { wLang = _agent.wWrittenLang, wTelNo = _telRecord.wTel });
                                }
                            } else {
                                _usrTelRt = new GetUsrSMSTel_BASERt() { pAgentCodeIn = _agentCodeIn, pCustomerRid = 0, pSMSType = "", pType = "AGENT", pUserLineGrp = "" };
                                _usrTelRp = __repository.GetUsrSMSTel_BASE(_usrTelRt);
                                if (_usrTelRp.wRecordCount > 0) {
                                    GetUsrSMSTel_BASEResult _telRecordFirst = _usrTelRp.wLst.FirstOrDefault();
                                    _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = _telRecordFirst.wTel, wAgentCodeIn = _telRecordFirst.wAgentCodeIn });
                                }
                            }
                        }

                        _sendGrp = string.Join(";", wAgentLst);
                        _smsSingleRoom = UcAgentListVM.AgentList.FirstOrDefault().wSmsSingleRoom;
                    }
                    if (extraNumberLst != null) {
                        foreach (string number in extraNumberLst) {
                            _agentTelList.Add(new Share.Models.SMS.eSMSTelDtl() { wTelNo = number, wAgentCodeIn = wExtraNumber });
                        }
                        if (!string.IsNullOrEmpty(_sendGrp))
                            _sendGrp += ";";
                        _sendGrp += wExtraNumber;
                    }
                    string _u = string.Empty;
                    _sendGrp += ";";
                    Share.Models.SMS.eSMSExten _data = new Share.Models.SMS.eSMSExten() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wMessage = wMessage + GetSMSRemark(),
                        wSendGrp = _sendGrp ?? string.Empty,
                        wRelatedAgentCodeIn = string.Empty,
                        wSendDateTime = DateTime.UtcNow.AddHours(8),
                        wShift = LoginInfo.wInputShift,
                        wType = __SmsTemplateType.ToString(),
                        wStatus = _smsStatusBase,
                        wRoomId = null,
                        wIsSentUpLvl = 'N',
                        wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                        wReferRid = __ReferRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wSendType = "MANUAL"
                    };

                    char[] _langSeparators = new char[] { '|' };
                    string[] _lang = __langStr.Split(_langSeparators, StringSplitOptions.None);
                    string _hotLineScript = "";
                    List<Share.Models.SMS.eSMSTelDtl> _eSMSTelDtlLst = new List<Share.Models.SMS.eSMSTelDtl>();
                    foreach (string _l in _lang) {
                        if (__SmsTemplateType != SMSTemplateType.SMS_CUSTWINLOSS_OPEN && __SmsTemplateType != SMSTemplateType.SMS_CUSTWINLOSS_EXIT &&
                            __SmsTemplateType != SMSTemplateType.SMS_ROLLDAILYSHARE && __SmsTemplateType != SMSTemplateType.SMS_ROLLDAILY && __SmsTemplateType != SMSTemplateType.SMS_BECOMESHAREHOLDER
                            && __SmsTemplateType != SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2) {
                            _hotLineScript = appendHotlineScript(_smsSingleRoom.ToString(), translateCHN(_l));
                        } else {
                            _hotLineScript = "";
                        }
                        Share.Models.SMS.eSMSMessage _msg = new Share.Models.SMS.eSMSMessage {
                            wLang = _l,
                            wRefRowID = __eSMSLst.Count,
                            wMessage = wMessage + GetSMSRemark()
                        };
                        __smsMsgLst.Add(_msg);

                        foreach (Share.Models.SMS.eSMSTelDtl _agentTel in _agentTelList) {
                            _agentTel.wLang = _l;
                            _eSMSTelDtlLst.Add(_agentTel);
                        }
                    }
                    __eSMSLst.Add(_data);
                    Share.Models.SMS.SetProcessSMSModel _rt = new Share.Models.SMS.SetProcessSMSModel() {
                        pDataSMS = __eSMSLst,
                        pDataSMSMsg = __smsMsgLst,
                        pMainCompNo = LoginInfo.wCompNo,
                        pDataSMSTelDtl = _eSMSTelDtlLst
                    };

                    if (__SmsTemplateType == SMSTemplateType.SMS_MANUAL_OPERATE) {
                        //營運手動SMS               
                        _u = await smsDomainService.SendSMSOperate(_rt);
                    } else {
                        _u = await smsDomainService.SendSMS(_rt);
                    }
                    if (_u == "OK") {
                        ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                        base.PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + smsDomainService.SendSMS(_rt));
                    }
                    IsBusy = false;
                } else {
                    SUNERPSMSQueueProcsActionType actionType;
                    string successfulMsg, failMsg;
                    if (updatedPendingManualSMSXML == null) {
                        actionType = SUNERPSMSQueueProcsActionType.INSERT;
                        successfulMsg = Lang.txtSendSMSSuccess;
                        failMsg = Lang.txtSendSMSFail;
                    } else {
                        actionType = SUNERPSMSQueueProcsActionType.UPDATE;
                        successfulMsg = Lang.txtUpdateSMSSuccess;
                        failMsg = Lang.txtUpdateSMSFail;
                    }
                    SetSUNERPManualScheduleJsonRequest jsonRequest = new SetSUNERPManualScheduleJsonRequest(LoginInfo.wCompNo, LoginInfo.wUserRid ?? 0, wMessage, wRemark, wAgentLst, extraNumberLst);
                    UpdateSMSToDB(JsonConvert.SerializeObject(jsonRequest), string.Empty, SUNERPSMSQueueProcsRecStatus.PENDING, ActionDT.Value,
                         actionType, successfulMsg, failMsg);
                }


                IsSendEnable = IsHoldEnable = true;
            }
        }

        private void DeleteSMS() {
            UpdateSMSToDB(updatedPendingManualSMSXML.JsonRequest, DELETE_RESPONSE, SUNERPSMSQueueProcsRecStatus.CANCELLED, updatedPendingManualSMSXML.ActionDT, SUNERPSMSQueueProcsActionType.UPDATE, Lang.txtDeleteSMSSuccess, Lang.txtDeleteSMSFail);
        }

        private async void UpdateSMSToDB(string pJsonRequest, string pResponse, SUNERPSMSQueueProcsRecStatus pRecStatus, DateTime pActionDT, SUNERPSMSQueueProcsActionType pActionType, string pSuccessMsg, string pFailMsg) {
            IsBusy = true;
            {
                DateTime currentTime = DateTime.Now;
                long userRID = LoginInfo.wUserRid ?? 0;
                DateTime crtDT;
                long crtBy;
                long rowID;
                if (pActionType == SUNERPSMSQueueProcsActionType.INSERT) {
                    rowID = 0;
                    crtDT = currentTime;
                    crtBy = userRID;
                } else {
                    rowID = updatedPendingManualSMSXML.RowID;
                    crtDT = updatedPendingManualSMSXML.CrtDT;
                    crtBy = updatedPendingManualSMSXML.CrtBy;
                }
                SetSUNERPSMSQueProcsXML[] requestInXML = new SetSUNERPSMSQueProcsXML[1] {
                    new SetSUNERPSMSQueProcsXML(){
                        RowID = rowID,
                        CompNo = LoginInfo.wCompNo,
                        SMSType = SUNERPSMSType.MANUAL_SCHEDULE,
                        ReferRID = 0,
                        UUID = string.Empty,
                        JsonRequest = pJsonRequest,
                        JsonContent = string.Empty,
                        RecStatus = (char)pRecStatus,
                        CrtDT = crtDT,
                        CrtBy = crtBy,
                        UpdDT = currentTime,
                        UpdBy = userRID,
                        Response = pResponse,
                        Priority = 5,
                        ActionDT = pActionDT
                    }
                };
                SetSUNERPSMSQueProcsRt _rt = new SetSUNERPSMSQueProcsRt() {
                    pXML = requestInXML,
                    bActionType = (char)pActionType
                };
                var rp = await smsDomainService.SetSUNERPSMSQueProcsAsync(_rt);
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, pSuccessMsg);
                    base.PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, pFailMsg);
                }
            }

            IsBusy = false;
            IsSendEnable = IsHoldEnable = true;
        }

        private string translateCHN(string lang) {
            return (lang == "CHN") ? "HKG" : lang;
        }

        #endregion "functions"

    }
}
