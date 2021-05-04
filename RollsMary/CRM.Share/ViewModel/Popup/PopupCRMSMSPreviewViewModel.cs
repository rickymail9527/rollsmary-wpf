using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using Microsoft.International.Converters.TraditionalChineseToSimplifiedConverter;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Share.ViewModel.Popup {

    public class PopupCRMSMSPreviewViewModel : ViewModelBase {
        public Service.ShareRepository __repository = new Service.ShareRepository();

        //private bool __addHotlineScript = true;
        private string __SmsTemplateType = SMSTemplateType.SMS_MANUAL;

        private string __SmsTemplateMainTypeKey = string.Empty;
        private long __SmsRefKey;
        private string __SmsLang = string.Empty;
        private string __langStr = "HKG";
        private Int64 __ReferRid = 0;
        private string __ReferData = string.Empty;
        private bool _isSendToSunProple;
        private bool _isFirstLoad = true;

        //private DateTime? __SMSActionDt;
        private string __action = string.Empty;

        private List<GetSMSTemplateByPrefixResult> __smsTemplateLst = new List<GetSMSTemplateByPrefixResult>();
        private string __Guid = string.Empty;
        private string __agentCodeIn = "";

        // Send SunPeople需要用到戶口，SMS不需要
        // 保存一份緩存 
        GetAgentByAgentCodeResult __agent;
        private string AgentCodeDisplayName => __agent == null ? null : $"[{__agent.wAgentCode_Display}](rollsmary://{__agent.wAgentCodeIn}){__agent.wCName}";

        public PopupCRMSMSPreviewViewModel() {
            //SendCommand = new RelayCommand(OnSendCommand);
            //CancelCommand = new RelayCommand(OnCancelCommand);
            PreviewCommand = new RelayCommand(OnPreviewCommand);
            LangConvertCommand = new RelayCommand(OnLangConvertCommand);
        }

        //Cleanup Action

        #region Cleanup

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupCRMSMSPreviewViewModel>(TypeKey);
            /**************************************************************/
        }

        #endregion Cleanup

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPCRMSMSPREVIEW;
            ModuleTitle = "POPUPCRMSMSPREVIEW";
            this.TitleName = Lang.txtPopupSMSPreview;
            //setTemplateMode();
            base.Set_ViewModel();
        }

        #region Data Binding
        private Visibility __isTelNoVisible = Visibility.Visible;
        public Visibility IsTelNoVisible {
            get { return __isTelNoVisible; }
            set { Set(() => IsTelNoVisible, ref __isTelNoVisible, value); }
        }
        private Visibility __isExtraNumberVisible = Visibility.Visible;
        public Visibility IsExtraNumberVisible {
            get { return __isExtraNumberVisible; }
            set { Set(() => IsExtraNumberVisible, ref __isExtraNumberVisible, value); }
        }

        private Visibility __isAgentAuthTelVisible;
        public Visibility IsAgentAuthTelVisible {
            get { return __isAgentAuthTelVisible; }
            set { Set(() => IsAgentAuthTelVisible, ref __isAgentAuthTelVisible, value); }
        }


        private ObservableCollection<Option> __TemplateTypeLst;

        public ObservableCollection<Option> TemplateTypeLst {
            get { return this.__TemplateTypeLst; }
            set {
                Set(() => TemplateTypeLst, ref __TemplateTypeLst, value);
                RaisePropertyChanged("TemplateTypeLst");
            }
        }

        private string _SelectedTemplateType;

        public string SelectedTemplateType {
            get { return this._SelectedTemplateType; }
            set {
                Set(() => SelectedTemplateType, ref _SelectedTemplateType, value);
                if (!string.IsNullOrEmpty(SelectedTemplateType)) {
                    LoadLang(SelectedTemplateType);
                }
            }
        }

        private Visibility _IsVisWarningMsg;
        public Visibility IsVisWarningMsg {
            get { return _IsVisWarningMsg; }
            set {
                Set(() => IsVisWarningMsg, ref _IsVisWarningMsg, value);
            }
        }

        private ObservableCollection<Option> __LangLst;

        public ObservableCollection<Option> LangLst {
            get { return this.__LangLst; }
            set {
                Set(() => LangLst, ref __LangLst, value);
                RaisePropertyChanged("LangLst");
            }
        }

        private string _SelectedLang;

        public string SelectedLang {
            get { return this._SelectedLang; }
            set {
                Set(() => SelectedLang, ref _SelectedLang, value);
                __langStr = LangCodeToCountryCode(SelectedLang);
            }
        }

        private string _LangConvertContent;

        public string LangConvertContent {
            get { return this._LangConvertContent; }
            set {
                Set(() => LangConvertContent, ref _LangConvertContent, value);
            }
        }

        private ObservableCollection<Option> __LangConvertLst;

        public ObservableCollection<Option> LangConvertLst {
            get { return this.__LangConvertLst; }
            set {
                Set(() => LangConvertLst, ref __LangConvertLst, value);
                RaisePropertyChanged("LangConvertLst");
            }
        }

        private string _SelectedLangConvert;

        public string SelectedLangConvert {
            get { return this._SelectedLangConvert; }
            set {
                Set(() => SelectedLangConvert, ref _SelectedLangConvert, value);
            }
        }

        private ObservableCollection<GetSMSHistoryResult> __SMSHistoryData;

        public ObservableCollection<GetSMSHistoryResult> SMSHistoryData {
            get { return __SMSHistoryData; }
            set { Set(() => SMSHistoryData, ref __SMSHistoryData, value); }
        }

        private ObservableCollection<GetSMSTemplateByPrefixResult> __SMSTemplateByPrefixData;

        public ObservableCollection<GetSMSTemplateByPrefixResult> SMSTemplateByPrefixData {
            get { return __SMSTemplateByPrefixData; }
            set { Set(() => SMSTemplateByPrefixData, ref __SMSTemplateByPrefixData, value); }
        }

        private ObservableCollection<GetAgentAuthTelByCodeInResult> __agentAuthTelListData;

        public ObservableCollection<GetAgentAuthTelByCodeInResult> AgentAuthTelListData {
            get { return __agentAuthTelListData; }
            set { Set(() => AgentAuthTelListData, ref __agentAuthTelListData, value); }
        }


        private GetSMSHistoryResult _SMSHistoryRec;

        public GetSMSHistoryResult SMSHistoryRec {
            get {
                return _SMSHistoryRec;
            }
            set {
                Set(() => SMSHistoryRec, ref _SMSHistoryRec, value);
                SelectedTemplateType = SMSHistoryRec.wType;
                SelectedLang = CountryCodeToLangCode(SMSHistoryRec.wLang);
                if (!__SmsTemplateType.ToString().ToUpper().Contains("REFUND")) {
                    // 用歷史記錄重發SMS，要將SMS嘅戶口鏟走佐佢
                    wMessage = this.Trim(CountryCodeToLangCode(SMSHistoryRec.wMessage), this.AgentCodeDisplayName);
                    if (wMessage.Contains(Lang.txtTitle_MDFollow)) {
                        string[] sArray = wMessage.Split(new string[] { Lang.txtTitle_MDFollow }, StringSplitOptions.RemoveEmptyEntries);
                        wMessage = sArray[0].TrimEnd(new[] { ' ', '\r', '\n' });
                    }
                }
            }
        }

        private string Trim(string input, string replace) {
            if (!string.IsNullOrWhiteSpace(input) && !string.IsNullOrWhiteSpace(replace)) {
                return input.StartsWith(replace) ? Trim(input.Substring(replace.Length).TrimStart(new[] { ' ', '\r', '\n' }), replace) : input;
            }

            return input;
        }

        #endregion Data Binding

        #region SMS Command

        public override void Run_SMSCommand() {
            if (ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE) {
                this.SendSMSForInventory();
            } else {
                this.SendSMS();
            }

            base.Run_SMSCommand();
        }

        public override bool Before_SMSCommand() {
            __action = "Q";
            // 如果顯示電話號碼的時候才Check電話是否為空
            if (IsTelNoVisible == Visibility.Visible && (string.IsNullOrEmpty(wExtraTelNo) && string.IsNullOrEmpty(wExtraNumber))) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentNotFound);
                return false;
            } else if (string.IsNullOrEmpty(wMessage)) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                return false;
            }
            if (ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER && (AgentAuthTelListData == null || AgentAuthTelListData?.Count <= 0 || string.IsNullOrWhiteSpace(string.Join(",", AgentAuthTelListData.Select(s => s.wTel))))) {
                ShowMessage(DialogType.Error, Lang.msgInfoIVRMissingTelExt);
                return false;
            }
            return base.Before_SMSCommand();
        }

        #endregion SMS Command

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            //Set_CommandEnable(CommandLst.SMSCommand, true);

            IsVisWarningMsg = Visibility.Collapsed;
            IsTelNoVisible = (ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_INVENTORY_PURCHASE || ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER) ? Visibility.Collapsed : Visibility.Visible;
            IsAgentAuthTelVisible = ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER ? Visibility.Visible : Visibility.Collapsed;
            SelectedTemplateType = "";
            string _templateType = "";
            if (ParamIn.bPageActionType != null && (!string.IsNullOrEmpty(ParamIn.bRefNo) || !string.IsNullOrEmpty(ParamIn.bGuid))) {
                __SmsTemplateType = (ParamIn.bPageActionType).ToString();
                __SmsTemplateMainTypeKey = ParamIn.bRefNo;
                __SmsRefKey = ParamIn.bRowID;
                __ReferRid = __SmsRefKey;
                __Guid = ParamIn.bGuid ?? "";

                GetSMSHistory_ShareRp _smsHistory = __repository.GetSMSHistory(new GetSMSHistory_ShareRt() { pReferRowID = __SmsRefKey, pSMSType = __SmsTemplateMainTypeKey, bIp = LoginInfo.wCurrentIp });
                if (_smsHistory != null && _smsHistory.wRecordCount > 0) {
                    GetSMSHistoryResult[] _lst = _smsHistory.wLst;
                    SMSHistoryData = new ObservableCollection<GetSMSHistoryResult>(_lst.OrderByDescending(q => q.wSendDateTime));
                }

                if (ParamIn?.bRefNo != null && ParamIn.bRefNo.Contains("SMS_CRM_ADDITIONALEXPENSES")) {
                    GetSMSAdditionalExpensesBookingRp _smsAdditionalExpenses = __repository.GetSMSAdditionalExpensesBooking(new GetSMSAdditionalExpensesBookingRt() {
                        pBookingRid = ParamIn.bRowID,
                        pGuid = null,
                        bLangCd = "zh-tw",
                        bIp = LoginInfo.wCurrentIp
                    });
                    if (_smsAdditionalExpenses != null && _smsAdditionalExpenses.wLst.Count() > 0) {
                        IsExtraNumberVisible = _smsAdditionalExpenses.wLst[0].wExpenseTypeCode == "000" ? Visibility.Collapsed : Visibility.Visible;
                    }
                }

                // Default Language
                if (ParamIn.bRefNo == "SMS_CRM_PURCHASE_REMINDER" && !string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                    var _rp = __repository.GetSMSLangByAgentCodeIn(new GetSMSLangByAgentCodeInRt() { pAgentCodeIn = ParamIn.bAgentCodeIn });
                    if (_rp?.wRecordCount > 0)
                        __SmsLang = _rp.wLst.FirstOrDefault().wLangCd;
                    if (__SmsLang == "jp-JP" || __SmsLang == "th-TH")
                        __SmsLang = "en-US";
                    var _telRp = __repository.GetServiceCounterDeptTel(new GetServiceCounterDeptTel_ShareRt() { pRowID = LoginInfo.wServiceCounterRid, pDeptCd = "MEMBER" });
                    if (_telRp.wLst.Count() > 0)
                        __ReferData = _telRp.wLst.FirstOrDefault().wServiceCounterTel;

                } else {
                    __SmsLang = "zh-TW";
                }

                //------------------------------------------------------
                LoadTemplateType(__SmsTemplateMainTypeKey);
                if (ParamIn.bRefNo == "SMS_CRM_HOTELCHANGE") {
                    if (ParamIn.bData != null) {
                        _templateType = ((RollsMary.Share.Models.SMS.SetSMSPreviewModel)ParamIn.bData).pExtNo;
                        __ReferData = ((RollsMary.Share.Models.SMS.SetSMSPreviewModel)ParamIn.bData).pTelNo;
                    }
                    SelectedTemplateType = _templateType;
                } else if (ParamIn.bRefNo == "SMS_CRM_ROOMBOOKING") {
                    if (ParamIn.bData != null) {
                        __ReferData = ((RollsMary.Share.Models.SMS.SetSMSPreviewModel)ParamIn.bData).pTelNo;
                    }
                    SelectedTemplateType = __SmsTemplateType.ToString();
                } else {
                    SelectedTemplateType = __SmsTemplateType.ToString();
                }

                if (LangLst != null && LangLst.Where(q => q.Key == __SmsLang).Any())
                    SelectedLang = __SmsLang;

                LoadLangConvert();
            } else {
                IsSendEnable = false;
            }
            SelectedLangConvert = "zh-TW";
            LangConvertContent = Lang.txtLangConvert_TWCN;

            OnPreviewCommand();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET") {
                IsTelMask = false;
            } else  {
                SendSMS();
            }
            
        }

        #region getter and setter

        private string _wExtraNumber = "";
        public string wExtraNumber { get { return _wExtraNumber; } set { Set(() => wExtraNumber, ref _wExtraNumber, value); } }

        private string _wExtraTelNo = "";
        public string wExtraTelNo { get { return _wExtraTelNo; } set { Set(() => wExtraTelNo, ref _wExtraTelNo, value); } }

        private string _wMessage = "";
        public string wMessage { get { return _wMessage; } set { Set(() => wMessage, ref _wMessage, value); } }

        private bool _IsSendEnable = true;
        public bool IsSendEnable { get { return _IsSendEnable; } set { Set(() => IsSendEnable, ref _IsSendEnable, value); } }

        private Visibility _VisHold = Visibility.Visible;
        public Visibility VisHold { get { return _VisHold; } set { Set(() => VisHold, ref _VisHold, value); } }

        private bool _IsTelMask = true;
        public bool IsTelMask {
            get { return _IsTelMask; }
            set { Set(() => IsTelMask, ref _IsTelMask, value); }
        }

        #endregion getter and setter

        //commands

        #region "commands"

        // public ICommand SendCommand { get; set; }
        //  public ICommand CancelCommand { get; set; }
        public ICommand PreviewCommand { get; set; }

        public ICommand LangConvertCommand { get; set; }

        private ICommand _ShowTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (_ShowTelCommand == null) {
                    _ShowTelCommand = new RelayCommand<object>((param) => OnShowTel());
                }
                return _ShowTelCommand;
            }
        }

        #endregion "commands"

        //functions

        #region "functions"

        private void OnModifyCommand(object obj) {
            Button tb = obj as Button;
        }

        private void OnPreviewCommand() {
            // Checking Input
            if (string.IsNullOrEmpty(SelectedTemplateType)) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing + " - " + Lang.txtSMSTemplateType);
                return;
            } else if (string.IsNullOrEmpty(SelectedLang)) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing + " - " + Lang.txtSMSLang);
                return;
            }

            List<RollsMary.Share.Models.SMS.SetSMSModel> smsModelList = new List<RollsMary.Share.Models.SMS.SetSMSModel>();
            RollsMary.Share.Models.SMS.SetSMSModel _smsModel = new RollsMary.Share.Models.SMS.SetSMSModel();
            _smsModel.RowID = __SmsRefKey;

            if (ParamIn.bRefNo == "SMS_CRM_HOTELCHANGE") {
                _smsModel.SMSType = SMSTemplateType.SMS_CRM_HOTELCHANGE;
                _smsModel.pExtNo = SelectedTemplateType.Replace("SMS_CRM_HOTELCHANGE_", "");
                _smsModel.pGuid = ParamIn.bGuid;
                _smsModel.pRefNoBPlay = __ReferData;

            } else if (ParamIn.bRefNo == "SMS_CRM_AIRTICKETCLIENT" || ParamIn.bRefNo == "SMS_CRM_HELICLIENT") {
                _smsModel.SMSType = SelectedTemplateType;
                _smsModel.pExtNo = ParamIn.bType;
                _smsModel.pGuid = (string)ParamIn.bData;
            } else {
                _smsModel.SMSType = SelectedTemplateType;      //  __SmsTemplateType;
                _smsModel.pGuid = ParamIn.bGuid;
                _smsModel.pRefNoBPlay = __ReferData;
            }

            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = LoginInfo.wUserRid;
            _smsModel.pPreviewMode = true;
            _smsModel.pLangCd = SelectedLang;
            _smsModel.pNotSendSMS = true;

            // Special Case to handle  --------------------------------
            //RollsMary.Share.Models.SMS.SetSMSModel _smsMdl = new RollsMary.Share.Models.SMS.SetSMSModel();
            // _smsMdl = (RollsMary.Share.Models.SMS.SetSMSModel)ParamIn.bData;
            /*
            if (ParamIn.bRefNo == "SMS_CRM_ROOMBOOKING") {
                if (_smsMdl != null) {
                    _smsModel.pNotSendSMS = _smsMdl.pNotSendSMS;
                    _smsModel.pRowIDList = _smsMdl.pRowIDList;
                    _smsModel.pExtNo = _smsMdl.pExtNo;
                }
            }*/
            //if (ParamIn.bRefNo == "SMS_CRM_HOTELCHANGE") {
            //    if (_smsMdl != null) {
            //        _smsModel.SMSType = (SMSTemplateType)Enum.Parse(typeof(SMSTemplateType), "SMS_CRM_HOTELCHANGE");
            //        _smsModel.pExtNo = SelectedTemplateType.Replace("SMS_CRM_HOTELCHANGE_", "");
            //    }
            //}
            //-----------------------------------------------

            smsModelList.Add(_smsModel);
            try {
                var _smsList = BaseSetSMSCRMSync(smsModelList);
                IList _SMSResultList = (IList)(_smsList);
                if (_SMSResultList.Count > 0 && _SMSResultList[0] is RollsMary.Share.Models.SMS.SMSResultModel) {
                    RollsMary.Share.Models.SMS.SMSResultModel _sms = (RollsMary.Share.Models.SMS.SMSResultModel)_SMSResultList[0];

                    // insert for first Time
                    if (string.IsNullOrEmpty(__agentCodeIn))
                        __agentCodeIn = _sms.wAgentCodeIn;

                    if (string.IsNullOrEmpty(wExtraNumber) && (IsExtraNumberVisible == Visibility.Visible))
                        wExtraNumber = _sms.wTelNo;

                    if (string.IsNullOrEmpty(wExtraTelNo))
                        wExtraTelNo = _sms.wExtraTelNo;

                    // Show Warning By Flag 
                    //----------------------------------------------------------------------------------
                    GetAgentSMSPreferenceRp _rp = __repository.GetAgentSMSPreference(new GetAgentSMSPreferenceRt() { pAgentCodeIn = __agentCodeIn, pSmsType = SelectedTemplateType, bIp = LoginInfo.wCurrentIp });
                    if (_rp != null && _rp.wRecordCount > 0) {
                        if (_rp.wLst != null && _rp.wLst.FirstOrDefault().wIsIgnore == 'Y') {
                            IsVisWarningMsg = Visibility.Visible;
                        } else {
                            IsVisWarningMsg = Visibility.Collapsed;
                        }
                    } else {
                        IsVisWarningMsg = Visibility.Collapsed;
                    }
                    //-----------------------------------


                    wMessage = _sms.wMessage;
                    __agent = new GetAgentByAgentCodeResult() {
                        wCName = _sms.wAgentCName,
                        wEName = _sms.wAgentEName,
                        wAgentCodeIn = _sms.wAgentCodeIn,
                        wAgentCode = _sms.wAgentCode,
                        wTelSMS = _sms.wTelNo,
                        wAgentCode_Display = _sms.wAgentCode_Display
                    };

                    if (IsAgentAuthTelVisible == Visibility.Visible && _isFirstLoad) {
                        if (!string.IsNullOrEmpty(__agentCodeIn)) {
                            GetAgentAuthTelByCodeInRp _agentRp = __repository.GetAgentAuthTelByCodeIn(new GetAgentAuthTelByCodeInRt() { pAgentCodeIn = __agentCodeIn, bIp = LoginInfo.wCurrentIp });
                            if (_agentRp.wLst?.Count() > 0) {
                                AgentAuthTelListData = new ObservableCollection<GetAgentAuthTelByCodeInResult>(_agentRp.wLst);
                            }
                        }
                        //庫存採購 短訊預覽界面 添加貨到通知人
                        if (!string.IsNullOrWhiteSpace(ParamIn.bMsg)) {

                            GetAgentAuthTelByCodeInResult _rec = new GetAgentAuthTelByCodeInResult() {
                                wAuthIdentityName = "",
                                wCName = ParamIn.bMsg,
                                wTel = string.IsNullOrWhiteSpace(_sms?.wTelNo) ? "" : _sms.wTelNo
                            };

                            if (AgentAuthTelListData == null)
                                AgentAuthTelListData = new ObservableCollection<ShareService.GetAgentAuthTelByCodeInResult>();

                            AgentAuthTelListData.Add(_rec);
                        }
                        _isFirstLoad = false;
                    }

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgErrSMS + ex.Message);
            }
        }

        private void OnLangConvertCommand() {
            if (!string.IsNullOrEmpty(wMessage)) {
                if (SelectedLangConvert == "zh-TW") {
                    SelectedLangConvert = "zh-CN";
                    LangConvertContent = Lang.txtLangConvert_CNTW;
                    wMessage = ChineseConverter.Convert(wMessage, ChineseConversionDirection.TraditionalToSimplified);
                } else {
                    SelectedLangConvert = "zh-TW";
                    LangConvertContent = Lang.txtLangConvert_TWCN;
                    wMessage = ChineseConverter.Convert(wMessage, ChineseConversionDirection.SimplifiedToTraditional);
                }
            }
        }

        //private void OnCancelCommand() {
        //    base.PopupClose();
        //}
        private void HoldData(string type) {
        }

        /*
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
        }*/

        private async void SendSMS() {
            string _sendGrp = string.Empty;
            string _smsStatus = string.Empty;
            string _smsStatusBase = string.Empty;
            string _smsMessage = string.Empty;
            string _sendNumber = string.Empty;
            List<RollsMary.Share.Models.SMS.eSMSExten> __eSMSLst = new List<RollsMary.Share.Models.SMS.eSMSExten>();
            List<RollsMary.Share.Models.SMS.eSMSMessage> __smsMsgLst = new List<RollsMary.Share.Models.SMS.eSMSMessage>();

            //char? _smsSingleRoom = 'N';
            _smsMessage = wMessage;
            _smsStatusBase = _smsStatus = __action;
            List<RollsMary.Share.Models.SMS.eSMSTelDtl> _agentTelList = new List<RollsMary.Share.Models.SMS.eSMSTelDtl>();
            _sendNumber = wExtraNumber;
            if (ParamIn.bPageActionType?.ToString() == SMSTemplateType.SMS_CRM_PURCHASE_REMINDER) {
                _sendNumber = string.Join(",", AgentAuthTelListData.Select(s => s.wTel));
            } else {
                _sendNumber += (!string.IsNullOrEmpty(wExtraNumber) && !string.IsNullOrEmpty(wExtraTelNo)) ? "," + wExtraTelNo : wExtraTelNo;
            }

            if (!string.IsNullOrWhiteSpace(_sendNumber)) {
                string[] extraNumberLst = _sendNumber.Split(',').Select(number => new { Key = number.Replace("-", "").Trim(), Value = number.Trim() }).GroupBy(item => item.Key).Select(group => group.First().Value).ToArray();
                _sendNumber = string.Join(",", extraNumberLst);
                foreach (string number in extraNumberLst) {
                    _agentTelList.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl() { wTelNo = number, wAgentCodeIn = _sendNumber });
                }

                if (!string.IsNullOrEmpty(_sendGrp))
                    _sendGrp += ";";
                _sendGrp += _sendNumber;
            }

            //_sendGrp += (!string.IsNullOrEmpty(wExtraNumber) && !string.IsNullOrEmpty(wExtraTelNo)) ? ";" + wExtraTelNo : wExtraTelNo;

            _sendGrp += ";";
            RollsMary.Share.Models.SMS.eSMSExten _data = new RollsMary.Share.Models.SMS.eSMSExten() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wLineGrp = LoginInfo.wLineGrp,
                wDate = DateTime.UtcNow.AddHours(8),
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wMessage = wMessage,
                wAgentLevel = 99,
                wSendGrp = _sendGrp ?? "",
                wRelatedAgentCodeIn = "",
                wSendDateTime = DateTime.UtcNow.AddHours(8),
                wShift = LoginInfo.wInputShift,
                wType = SelectedTemplateType,            //      __SmsTemplateType.ToString(),
                wStatus = _smsStatusBase,
                wRoomId = null,
                wIsSentUpLvl = 'N',
                wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                wReferRid = __ReferRid,
                wActionDt = null,  //__SMSActionDt,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wSendType = "AGENT"
            };

            char[] _langSeparators = new char[] { '|' };
            string[] _lang = __langStr.Split(_langSeparators, StringSplitOptions.None);
            //string _hotLineScript = "";
            List<RollsMary.Share.Models.SMS.eSMSTelDtl> _eSMSTelDtlLst = new List<RollsMary.Share.Models.SMS.eSMSTelDtl>();
            foreach (string _l in _lang) {
                RollsMary.Share.Models.SMS.eSMSMessage _msg = new RollsMary.Share.Models.SMS.eSMSMessage {
                    wLang = _l,
                    wRefRowID = __eSMSLst.Count,
                    wMessage = wMessage
                };
                __smsMsgLst.Add(_msg);

                foreach (RollsMary.Share.Models.SMS.eSMSTelDtl _agentTel in _agentTelList) {
                    _agentTel.wLang = _l;
                    _eSMSTelDtlLst.Add(_agentTel);
                }
            }
            __eSMSLst.Add(_data);

            RollsMary.Share.Models.SMS.SetProcessSMSModel _rt = new RollsMary.Share.Models.SMS.SetProcessSMSModel() {
                pDataSMS = __eSMSLst,
                pDataSMSMsg = __smsMsgLst,
                pMainCompNo = LoginInfo.wCompNo,
                pDataSMSTelDtl = _eSMSTelDtlLst
            };

            string _u = string.Empty;
            _u = await SendSMS(_rt);

            if (ParamIn.bPageActionType?.ToString() != SMSTemplateType.SMS_CRM_PURCHASE_REMINDER) {
                //酒店房間和房間相關的其他消費要發送到sunpeople 其他訂務不要發送到sunpeople
                if (ParamIn?.bRefNo != null && (ParamIn.bRefNo.Contains("SMS_CRM_RESTAURANT") || ParamIn.bRefNo.Contains("SMS_CRM_FERRY") || ParamIn.bRefNo.Contains("SMS_CRM_HELI")
                || ParamIn.bRefNo.Contains("SMS_CRM_SHOW") || ParamIn.bRefNo.Contains("SMS_CRM_AIRTICK") || ParamIn.bRefNo.Contains("SMS_CRM_PRIVATEPLANE")
                || ParamIn.bRefNo.Contains("SMS_CRM_LEADING") || ParamIn.bRefNo.Contains("SMS_CRM_VISA") || ParamIn.bRefNo.Contains("SMS_CRM_PICKUP") || ParamIn.bRefNo.Contains("SMS_CRM_TRAVELPACKAGE")
                || ParamIn.bRefNo.Contains("SMS_CRM_TOURGUID") || ParamIn.bRefNo.Contains("SMS_CRM_CHECKIN"))) {

                    _isSendToSunProple = false;

                } else if (ParamIn.bRefNo.Contains("SMS_CRM_ADDITIONALEXPENSES")) {
                    //其他消費要判斷是否是房間的其他消費，如果是就要添加發送到 sunpeople 否則不用
                    if (ParamIn?.bMsg != null && Convert.ToInt64(ParamIn.bMsg) > 0)
                        _isSendToSunProple = true;
                    else
                        _isSendToSunProple = false;
                } else {
                    _isSendToSunProple = true;
                }

                // 添加發送到 sunpeople 的功能 navin --2018-01-05
                GetSMSSendToSunPeopleRp _rp = __repository.GetSMSSendToSunPeople(new GetSMSSendToSunPeopleRt() { pReqAgentCodeIn = __agentCodeIn, bIp = LoginInfo.wCurrentIp });
                if (_rp != null && _rp.wRecordCount > 0) {
                    string _names = string.Join(",", _rp.wLst.Select(p => p.wADAccount));
                    _eSMSTelDtlLst.Clear();
                    __eSMSLst.Clear();
                    _eSMSTelDtlLst.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl() { wTelNo = _names, wIsSunPeopleID = 'A' });

                    //有發送到Sunpeople 跟進人的預訂SMS 都要加上客戶及user的特別code
                    if (!string.IsNullOrEmpty(__agentCodeIn)) {
                        wMessage = $"{this.AgentCodeDisplayName}\r\n{wMessage}";
                        var _followUsr = __repository.GetFollowUsrToSunPeople(new GetFollowUsrToSunPeopleRt() { pAgentCodeIn = __agentCodeIn, bIp = LoginInfo.wCurrentIp });
                        if (!string.IsNullOrEmpty(_followUsr)) {
                            _followUsr = _followUsr.Replace("\\r\\n", "\r\n");
                            wMessage = $"{wMessage}\r\n{_followUsr}";
                        }
                        var _followUsrVIP = __repository.GetFollowUsrVIPToSunPeople(new GetFollowUsrVIPToSunPeopleRt() { pAgentCodeIn = __agentCodeIn, bIp = LoginInfo.wCurrentIp });
                        if (!string.IsNullOrEmpty(_followUsrVIP)) {
                            _followUsrVIP = _followUsrVIP.Replace("\\r\\n", "\r\n");
                            wMessage = $"{wMessage}\r\n{_followUsrVIP}";
                        }

                    }

                    RollsMary.Share.Models.SMS.eSMSExten _sundata = new RollsMary.Share.Models.SMS.eSMSExten() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wLineGrp = LoginInfo.wLineGrp,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wMessage = wMessage,
                        wSendGrp = _names,
                        wAgentLevel = 99,
                        wRelatedAgentCodeIn = "",
                        wSendDateTime = DateTime.UtcNow.AddHours(8),
                        wShift = LoginInfo.wInputShift,
                        wType = SelectedTemplateType,            //      __SmsTemplateType.ToString(),
                        wStatus = _smsStatusBase,
                        wRoomId = null,
                        wIsSentUpLvl = 'N',
                        wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                        wReferRid = __ReferRid,
                        wActionDt = null,  //__SMSActionDt,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wSendType = "MANAGE"
                    };

                    __eSMSLst.Add(_sundata);

                    if (_isSendToSunProple) {
                        //--- 添加 group 的 Dtl 從 db 讀取 sunpeople 的 group id 會靈活很多
                        string _manageSMSType = "SMS_CRM_MDFOLLOW_SUNPEOPLE";
                        List<CRM_GetUsrSMSGroupBySMSTypeResult> _GetUsrSMSGroupBySMSTypeLst = new List<CRM_GetUsrSMSGroupBySMSTypeResult>();
                        _GetUsrSMSGroupBySMSTypeLst = __repository.CRM_GetUsrSMSGroupBySMSType(new CRM_GetUsrSMSGroupBySMSTypeRt() { pType = "MANAGE", pCompNo = 0, pSMSType = _manageSMSType }).wLst?.ToList();
                        //如有管理層
                        if (_GetUsrSMSGroupBySMSTypeLst.Count > 0) {
                            //管理層電話, 如果有2個管理層, 會所有管理層及電話以一個header 生成
                            List<CRM_GetUsrSMSTel_ForManageResult> _ManageSMSTelList = new List<CRM_GetUsrSMSTel_ForManageResult>();
                            _ManageSMSTelList = __repository.CRM_GetUsrSMSTel_ForManage(new ShareService.CRM_GetUsrSMSTel_ForManageRt() { pUserLineGrp = LoginInfo.wLineGrp, pSMSType = _manageSMSType, pLvlAgentCodeIn = __agentCodeIn, pCompNo = LoginInfo.wCompNo }).wLst?.ToList();

                            foreach (var _telRecord in _ManageSMSTelList) {
                                _eSMSTelDtlLst.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl {
                                    wTelNo = _telRecord.wTel,
                                    wSMSGrp = _telRecord.wSMSGrp,
                                    wIsIntApp = _telRecord.wIsIntApp,
                                    wIsSunPeople = _telRecord.wIsSunPeople,
                                    wIsUOApp = _telRecord.wIsUOApp,
                                    wIsUOSMS = _telRecord.wIsUOSMS
                                });
                            }
                        }
                        //--- 添加 group 的 dtl

                        // ++ Follower in VIP Team
                        CRM_GetSMSAgentFollowTelRt _telRt = new CRM_GetSMSAgentFollowTelRt() {
                            pSMSType = ParamIn.bPageActionType?.ToString(),
                            pReferRid = 0,
                            pAgentCodeIn = __agentCodeIn,
                            pDepartment = "HOUSEKEEPER",
                            pIsMainInCharge = "N"
                        };

                        CRM_GetSMSAgentFollowTelRp _telRp = __repository.CRM_GetSMSAgentFollowTel(_telRt);
                        if (_telRp.msg == "" || _telRp.msg == "OK") {
                            ObservableCollection<CRM_GetSMSAgentFollowTelResult> _SMSAgentFollowTel = new ObservableCollection<CRM_GetSMSAgentFollowTelResult>(_telRp.wLst);
                            List<CRM_GetSMSAgentFollowTelResult> AgentFollowLst = new List<CRM_GetSMSAgentFollowTelResult>();
                            AgentFollowLst = _SMSAgentFollowTel.Where(s => s.wIDType == "AD" && s.wSunPeopleID != "").ToList();

                            foreach (var _telRecord in AgentFollowLst) {
                                _eSMSTelDtlLst.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl {
                                    wTelNo = _telRecord.wSunPeopleID,
                                    wSMSGrp = "",
                                    wIsIntApp = 'N',
                                    wIsSunPeople = 'N',
                                    wIsUOApp = 'N',
                                    wIsUOSMS = 'N',
                                    wIsSunPeopleID = 'A'
                                });
                            }
                        }
                        // --

                    }
                    //為smsdtl的wLang賦值
                    foreach (string _l in _lang) {
                        foreach (RollsMary.Share.Models.SMS.eSMSTelDtl _agentTel in _eSMSTelDtlLst) {
                            _agentTel.wLang = _l;
                        }
                    }

                    //__eSMSLst與__smsMsgLst值必須一樣
                    // 把__eSMSLst的數據複製到__smsMsgLst
                    /***********************************************************/
                    __smsMsgLst.Clear();
                    foreach (var item in __eSMSLst) {
                        __smsMsgLst.Add(new RollsMary.Share.Models.SMS.eSMSMessage {
                            wMessage = item.wMessage,
                            wRefRowID = 0
                        });
                    }

                    foreach (string _l in _lang) {
                        __smsMsgLst.ForEach(item => item.wLang = _l);
                    }
                    /****************************************************************/

                    RollsMary.Share.Models.SMS.SetProcessSMSModel _sunRt = new RollsMary.Share.Models.SMS.SetProcessSMSModel() {
                        pDataSMS = __eSMSLst,
                        pDataSMSMsg = __smsMsgLst,
                        pMainCompNo = LoginInfo.wCompNo,
                        pDataSMSTelDtl = _eSMSTelDtlLst
                    };
                    _u = string.Empty;
                    _u = await SendSMS(_sunRt);
                }
                // end 添加發送到 sunpeople 的功能 navin --2018-01-05
            }

            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                base.PopupClose(true);
            } else {
                ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u);
            }
            IsBusy = false;
            IsSendEnable = true;
        }

        private async void SendSMSForInventory() {
            List<RollsMary.Share.Models.SMS.eSMSExten> __eSMSLst = new List<RollsMary.Share.Models.SMS.eSMSExten>();
            List<RollsMary.Share.Models.SMS.eSMSMessage> __smsMsgLst = new List<RollsMary.Share.Models.SMS.eSMSMessage>();
            var _sendSunPeople = false;

            var _rp = __repository.GetSMSSendToSunPeopleForInventory(new GetSMSSendToSunPeopleForInventoryRt() { pReqAgentCodeIn = __agentCodeIn, bIp = LoginInfo.wCurrentIp });
            if ((_rp?.wLst?.Length ?? 0) <= 0) {
                ShowMessage(DialogType.Warning, Lang.txtNoMDOrVipFollowUsr);
            } else if (_rp.wLst.All(item => string.IsNullOrWhiteSpace(item.wADAccount))) {
                ShowMessage(DialogType.Warning, Lang.txtNullADAccount);
            } else if (_rp.wLst.Any(item => string.IsNullOrWhiteSpace(item.wADAccount))) {
                var _followUsr = string.Join(",", _rp.wLst.Where(item => string.IsNullOrWhiteSpace(item.wADAccount)).Select(item => string.Compare(LoginInfo.wUsrSysLang, "en-GB", true) == 0 ? item.wName : item.wCName.IsNull(item.wName)));
                var _msg = string.Format(Lang.txtPatialNullADAccount + "\r\n({0})", _followUsr);
                _sendSunPeople = MessageBox.Show(_msg, TitleName, MessageBoxButton.YesNo) == MessageBoxResult.Yes;
            } else {
                _sendSunPeople = true;
            }

            if (_sendSunPeople) {
                var _smsStatusBase = __action;
                var _lang = __langStr.Split(new char[] { '|' }, StringSplitOptions.RemoveEmptyEntries);
                var _u = string.Empty;
                //var sms = new RollsMary.SMS.ViewModel.SMSProcess();

                var _names = string.Join(",", _rp.wLst.Where(item => !string.IsNullOrWhiteSpace(item.wADAccount)).Select(p => p.wADAccount));
                var _eSMSTelDtlLst = new List<RollsMary.Share.Models.SMS.eSMSTelDtl>();
                _eSMSTelDtlLst.Add(new RollsMary.Share.Models.SMS.eSMSTelDtl() { wTelNo = _names, wIsSunPeopleID = 'A' });

                __eSMSLst.Clear();
                __eSMSLst.Add(new RollsMary.Share.Models.SMS.eSMSExten() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wLineGrp = LoginInfo.wLineGrp,
                    wDate = DateTime.UtcNow.AddHours(8),
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wMessage = wMessage,
                    wSendGrp = _names,
                    wAgentLevel = 99,
                    wRelatedAgentCodeIn = "",
                    wSendDateTime = DateTime.UtcNow.AddHours(8),
                    wShift = LoginInfo.wInputShift,
                    wType = SelectedTemplateType,
                    wStatus = _smsStatusBase,
                    wRoomId = null,
                    wIsSentUpLvl = 'N',
                    wBatchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO),
                    wReferRid = __ReferRid,
                    wActionDt = null,  //__SMSActionDt,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wSendType = "MANAGE"
                });

                //為smsdtl的wLang賦值
                foreach (string _l in _lang) {
                    _eSMSTelDtlLst.ForEach(item => item.wLang = _l);
                }

                __smsMsgLst.Clear();
                foreach (var item in __eSMSLst) {
                    __smsMsgLst.Add(new RollsMary.Share.Models.SMS.eSMSMessage {
                        wMessage = item.wMessage,
                        wRefRowID = 0
                    });
                }

                foreach (string _l in _lang) {
                    __smsMsgLst.ForEach(item => item.wLang = _l);
                }

                var _sunRt = new RollsMary.Share.Models.SMS.SetProcessSMSModel() {
                    pDataSMS = __eSMSLst,
                    pDataSMSMsg = __smsMsgLst,
                    pMainCompNo = LoginInfo.wCompNo,
                    pDataSMSTelDtl = _eSMSTelDtlLst
                };
                _u = await SendSMS(_sunRt);

                if (_u == "OK") {
                    ShowMessage(DialogType.Information, Lang.txtSendSMSSuccess);
                    base.PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.txtSendSMSFail + "\n" + _u);
                }
            }

            IsBusy = false;
            IsSendEnable = true;
        }

        private static string CountryCodeToLangCode(string pCountryCode) {
            string _rtn = pCountryCode;
            switch (pCountryCode) {
                case "ENG":
                    _rtn = "en-US";
                    break;

                case "CHN":
                    _rtn = "zh-CN";
                    break;

                case "HKG":
                    _rtn = "zh-TW";
                    break;

                case "JPN":
                    _rtn = "jp-JP";
                    break;

                case "KOR":
                    _rtn = "ko-KO";
                    break;

                case "TH":
                    _rtn = "th-TH";
                    break;
            }
            return _rtn;
        }

        private static string LangCodeToCountryCode(string pLangCode) {
            string _rtn = pLangCode;
            switch (pLangCode) {
                case "en-US":
                    _rtn = "ENG";
                    break;

                case "zh-CN":
                    _rtn = "CHN";
                    break;

                case "zh-TW":
                    _rtn = "HKG";
                    break;

                case "jp-JP":
                    _rtn = "JPN";
                    break;

                case "ko-KR":
                    _rtn = "KOR";
                    break;

                case "th-TH":
                    _rtn = "TH";
                    break;
            }
            return _rtn;
        }

        #endregion "functions"

        private class grpByTemplateType {
            public string wTemplateType { get; set; }
        }

        private void LoadTemplateType(string pTemplateType) {
            try {
                ObservableCollection<Option> optLst = new ObservableCollection<Option>();
                ObservableCollection<Option> optLstOrderBy = new ObservableCollection<Option>();
                GetSMSTemplateByPrefix_ShareRp _smsTemplate = __repository.GetSMSTemplateByPrefix(new GetSMSTemplateByPrefix_ShareRt() { pTemplateTypePrefix = pTemplateType, bIp = LoginInfo.wCurrentIp });
                if (_smsTemplate != null && _smsTemplate.wRecordCount > 0) {
                    GetSMSTemplateByPrefixResult[] _lst = _smsTemplate.wLst;
                    SMSTemplateByPrefixData = new ObservableCollection<GetSMSTemplateByPrefixResult>(_lst);
                    var _grpLst = __SMSTemplateByPrefixData.GroupBy(x => new { x.wTemplateType })
                                  .Select(y => new grpByTemplateType() {
                                      wTemplateType = y.Key.wTemplateType
                                  });

                    if (pTemplateType == "SMS_CRM_HOTELCHANGE") {
                        // Hotel Collect Key
                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_HOTELCOLLECTKEY_ECI"), Key = pTemplateType + "_HOTELCOLLECTKEY_ECI" });
                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_COUNTERCOLLECTKEY_ECI"), Key = pTemplateType + "_COUNTERCOLLECTKEY_ECI" });

                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_COUNTERCOLLECTKEY_LC"), Key = pTemplateType + "_COUNTERCOLLECTKEY_LC" });
                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_HOTELCOLLECTKEY_LC"), Key = pTemplateType + "_HOTELCOLLECTKEY_LC" });

                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_COUNTERCOLLECTKEY_EX"), Key = pTemplateType + "_COUNTERCOLLECTKEY_EX" });
                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_HOTELCOLLECTKEY_EX"), Key = pTemplateType + "_HOTELCOLLECTKEY_EX" });

                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_COUNTERCOLLECTKEY_ECO"), Key = pTemplateType + "_COUNTERCOLLECTKEY_ECO" });
                        optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(pTemplateType + "_HOTELCOLLECTKEY_ECO"), Key = pTemplateType + "_HOTELCOLLECTKEY_ECO" });
                    } else {
                        foreach (grpByTemplateType result in _grpLst.ToList()) {
                            optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(result.wTemplateType), Key = result.wTemplateType });
                        }
                    }

                    // Sorting
                    foreach (Option result in optLst.OrderBy(s => s.Title)) {
                        optLstOrderBy.Add(result);
                    }
                    optLst = new ObservableCollection<Option>();
                    optLst = optLstOrderBy;

                    TemplateTypeLst = optLst;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadLang(string pTemplateType) {
            try {
                ObservableCollection<Option> optLst = new ObservableCollection<Option>();

                // remove subfix by special case
                if (pTemplateType.Contains("SMS_CRM_HOTELCHANGE") &&
                    (pTemplateType.Contains("_ECI") || pTemplateType.Contains("_LC") || pTemplateType.Contains("_EX") || pTemplateType.Contains("_ECO"))) {
                    pTemplateType = "SMS_CRM_HOTELCHANGE";
                }

                foreach (GetSMSTemplateByPrefixResult result in SMSTemplateByPrefixData.Where(q => q.wTemplateType == pTemplateType).ToList()) {
                    optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(result.wLang), Key = result.wLang });
                }
                LangLst = optLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadLangConvert() {
            try {
                ObservableCollection<Option> optLst = new ObservableCollection<Option>();
                optLst.Add(new Option { Title = "", Key = "" });
                optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey("zh-TW"), Key = "zh-TW" });
                optLst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey("zh-CN"), Key = "zh-CN" });
                LangConvertLst = optLst;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void OnShowTel() {
            __PageAgentCodeIn = __agent.wAgentCodeIn;
            SearchStr = "CRM - 訊息預覽 - 電話號碼";
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { });
            SearchStr = "";

        }


    }
}