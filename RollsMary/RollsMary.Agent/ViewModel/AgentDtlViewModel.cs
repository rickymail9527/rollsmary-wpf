using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using Newtonsoft.Json;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.ViewModel {

    /// <summary>
    /// 戶口資料 > 戶口列表 > 戶口管理
    /// </summary>
    public class AgentDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }
            if (UcPhotoVM2 != null) {
                UcPhotoVM2.ClearPhoto();
            }
            if (UcPhotoVM3 != null) {
                UcPhotoVM3.ClearPhoto();
            }
            if (UcPhotoVM4 != null) {
                UcPhotoVM4.ClearPhoto();
            }
            if (UcPhotoVM5 != null) {
                UcPhotoVM5.ClearPhoto();
            }
            if (UcPhotoVM6 != null) {
                UcPhotoVM6.ClearPhoto();
            }

            if (UcNationVM != null) {
                UcNationVM.Cleanup();
            }

            if (UcAgentCdVM1 != null) {
                UcAgentCdVM1.Cleanup();
            }
            if (UcAgentCdVM2 != null) {
                UcAgentCdVM2.Cleanup();
            }
            if (UcAgentCdVM3 != null) {
                UcAgentCdVM3.Cleanup();
            }
            if (UcAgentReferrerCdVM != null) {
                UcAgentReferrerCdVM.Cleanup();
            }

            if (UcTelVM != null) {
                UcTelVM.PropertyChanged -= UcTelVM_PropertyChanged;
                UcTelVM.Cleanup();
            }

            if (UcNameCardVM != null) {
                UcNameCardVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();
        public bool __isNew = false;
        public bool __isSensitiveAltered = false;
        public string __sensitiveDataChangedFieldStr = "";
        public string __key;
        public string __agentType;
        public int __thisLv = 1;
        public string __needGroupNo;
        public int __Level_wo_ShareGrp = 0;
        public string __sunCityline;
        public string __chkDuplicateType = "";
        private bool __btnDelete_IsEnabled = false;
        private string __currentIVRPwd;
        public object __orgAgent = new GetAgent_ByKeyResult();
        private GetAgent_ByKeyResult __orgAgent2 = new GetAgent_ByKeyResult();
        //2018-06-29 新授權SMS 原授權信息(未修改前)
        private AgentAuthAccessModel __orgAgentAuthAccess = new AgentAuthAccessModel();
        private string __wWebPassword = "";
        private bool __IsGenWebPassword = false;
        private char _actionType = 'U';
        private string __UpLvAgentGroupNo = "";
        private bool __IsAuthNeeded = false;
        private bool __IsSensitiveField = false;
        private char __orgStatus = 'A';
        private bool __isModified = false;
        private GetAgentExtByAgentCodeInResult __orgAgentExt = new GetAgentExtByAgentCodeInResult();
        private string AgentNation = string.Empty;
        private bool _sendSMS = true;
        private string _adminActionCode = "123";
        private bool __isCategoryInActiveWhiteList = false;//OP#33146-->2.加入"不活躍戶口" whitelist功能 (不會變不活躍的list),即是WhiteList不需要check
        private char _wIsEnableUcTelTab = 'T';

        private ObservableCollection<SMSTelModel> __TelData = new ObservableCollection<SMSTelModel>();

        private ObservableCollection<UcTelInputModel> __IVRTelData = new ObservableCollection<UcTelInputModel>();
        private List<GetUsrSMSGroupSetResult> __SMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __AppData = new List<GetUsrSMSGroupSetResult>();
        private List<GetUsrSMSGroupSetResult> __SCSMSData = new List<GetUsrSMSGroupSetResult>();
        private List<GetCRMAgentSMSPreferenceResult> __SMSCRMData = new List<GetCRMAgentSMSPreferenceResult>();
        private List<GetCRMAgentSMSPreferenceResult> __SMSEXPData = new List<GetCRMAgentSMSPreferenceResult>();
        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __SMSInputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
        private List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
        private List<GetTranLogDetailResult> agentDtlTranLogDetailList = new List<GetTranLogDetailResult>();
        private List<GetTranLogDetailResult> agentExtTranLogDetailList = new List<GetTranLogDetailResult>();
        //用於記錄Hit中的黑名單

        //用於記錄Hit中的黑名單
        private List<AgentBlackListCheckModel> _agenBlackListtCheckList = new List<AgentBlackListCheckModel>();
        private bool _IsMatchBlackList = false;
        private byte[] _wBytePhoto;
        bool _IsCheckBlackListTran = false;
        bool _IsCheckBlackList = false;

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTDTL;
            SetDtlTitleName(Lang.txtAgentDtl);
            ModuleTitle = Lang.txtAgentDtl;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
            var param = ((EditAgentMessage)ParamIn);




            IsEnabledCageUpdate = LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "AGENTDTL" && q.wActionType == "CAGEUPDATE").Select(s => s.wStatus).FirstOrDefault() == 'A';

            PageActionType = ParamIn.bActionType;
            RaisePropertyChanged("VisRemarkHis");

            IsNew = param.bActionType == ActionType.INSERT;
            __key = param.Key;
            __agentType = "AGENT";
            if (param.Key == "NewAgent" || param.Key == "EditAgent" || param.Key == "NewUnderAgent" || param.Key == "New2ndShareHolderGroup") {
                __agentType = "AGENT";
                SetDtlTitleName(Lang.txtAgentDtl);
                if (param.Key == "EditAgent" && LoginInfo.wIsCRM_AgentContactMethod) {
                    VisAddEditAgentExtMembership = Visibility.Visible;
                    //VisAddEditAgentSMSMessageSet = Visibility.Visible;
                } else {
                    VisAddEditAgentExtMembership = Visibility.Collapsed;
                    // VisAddEditAgentSMSMessageSet = Visibility.Collapsed;
                }

            } else if (param.Key == "NewStore" || param.Key == "EditStore") {
                __agentType = "STORE";
                SetDtlTitleName(Lang.txtTransferCard);
            } else if (param.Key == "NewAuthorize") {
                __agentType = "AUTH";
                SetDtlTitleName(Lang.wAuthoize);
            } else {
                __agentType = param.Key;
            }

            if (__isNew) {
                if (param.Agent != null) {
                    UpLvAgent = param.Agent;
                }
            }
            LoadData();
            LoadAgentLangLst();
            LoadCountryLst();
            LoadPlaceOfIssueLst();
            ChangeCreateBTMCardVisibility = Visibility.Collapsed;
            if (param.Key == "EditAgent" && LoginInfo.wIsBTM_Api) {
                CheckAgentCardExist(param.RowId.ToString());
            }
            if (param.Key == "EditAgent" && LoginInfo.wIsBTM_Api) {
                CheckAgentCardExist(param.RowId.ToString());
            }

            if (LoginInfo.wLineGrp == "JD") {
                if ((param.pAgentType != null && param.pAgentType.ToUpper() == "AGENT") && param.bActionType == ActionType.EDIT) {
                    SetIsEnabledAgentWithJDLineGrp(false);
                } else if ((param.pAgentType != null && param.pAgentType.ToUpper() == "AUTH") && param.bActionType == ActionType.EDIT) {
                    SetIsEnabledAuthWithJDLineGrp(false);
                } else {
                    SetIsEnabledAllWithJDLineGrp(true);
                }

            }

            if (SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_CRM_AGENT_CONTRACT" && x.wValue == "Y").Any()) {
                IsShowAgentContract = Visibility.Visible;
            } else {
                IsShowAgentContract = Visibility.Collapsed;
            }

            bool IsShowMTB = base.Check_RoleFunction("MTB_SMS", "AGENTDTL");
            VisEditMTBSMS = IsShowMTB ? Visibility.Visible : Visibility.Collapsed;

        }

        //Command Function


        public override bool Before_SaveCommand() {
            //如果有等待審批中的數據直接返回ERROR
            CheckAccountInfoApplicationByAgentCodeInRp _rp = new CheckAccountInfoApplicationByAgentCodeInRp();
            _rp = _repository.CheckAccountInfoApplicationByAgentCodeIn(new CheckAccountInfoApplicationByAgentCodeInRt() { pAgentCodeIn = (AgentDtlResult.wType == "AUTH") ? AgentDtlResult.wUpLvlAgentCodeIn : AgentDtlResult.wAgentCodeIn, pAlteredAgentCodeIn = AgentDtlResult.wAgentCodeIn ?? "" });
            if (_rp.wLst.Any()) {
                ShowMessage(DialogType.Error, Lang.global_MsgErrAccountApplicationInProgress);
                return false;
            }

            string errorMessage = "";
            bool noBindingMobileSunApps = false;

            foreach (var item in UcTelVM.TelData) {
                SMSTelModel _stm = new SMSTelModel();
                _stm = item as SMSTelModel;

                if (UcTelInputVM.InputDataList.Where(a => (a.wDialCode == _stm.wDialCode) && (a.wTel == _stm.wTel)).Count() == 0) {
                    noBindingMobileSunApps = true;
                    errorMessage += errorMessage == "" ? ("(+" + _stm.wDialCode + ")" + _stm.wTel) : (";(+" + _stm.wDialCode + ")" + _stm.wTel);
                }
            }

            //if (noBindingMobileSunApps)
            //{
            //    ShowMessage(DialogType.Error, Lang.global_txtTel + errorMessage + Lang.txtIsNotBindingMobileSunApps );
            //    return false;
            //}


            if (AgentDtlResult == null || OverseasAreaList == null) {
                return false;
            }
            if (string.IsNullOrEmpty(AgentDtlResult.wAgentCode) || string.IsNullOrEmpty(AgentDtlResult.wCName)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wAgentCode + ", " + Lang.wCName);
                return false;
            } else if (!string.IsNullOrEmpty(AgentDtlResult.wIOUContractNo) && !string.IsNullOrEmpty(AgentDtlResult.wLvl2CreditContractNo)) {
                ShowMessage(DialogType.Error, Lang.msgCannotExistSameTime_IOUAndCreditContractNo);
                return false;
            }
            // 
            var isAgentModified = CheckDataModified(__orgAgent2, AgentDtlResult);
            var isAgentExtMod = CheckDataModified(__orgAgentExt, AgentExtResult);
            //var isAgentTelSMSMod = UcTelInputVM.InputDataList.GetChange().Count() > 0 || UsrSMSTel_ByUser.GetChange().Count() > 0;
            var isAgentTelSMSMod = UsrSMSTel_ByAgentCodeIn.GetChange().Count() > 0 || UsrSMSTel_ByUser.GetChange().Count() > 0;


            __isModified = isAgentModified || isAgentExtMod;
            if (__isModified && isAgentTelSMSMod == false) {
                if ((AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') && (__orgStatus == AgentDtlResult.wStatus) || ((__orgStatus == 'I' && AgentDtlResult.wStatus == 'T' && __isModified) || (__orgStatus == 'T' && AgentDtlResult.wStatus == 'I' && __isModified))) {
                    ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                    return false;
                }
            }

            if (string.IsNullOrEmpty(AgentDtlResult.wAccountType)) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.wAccountType);
                return false;
            }

            //Check Agent CName
            if (!string.IsNullOrEmpty(AgentDtlResult.wCName)) {
                for (int i = 0; i < AgentDtlResult.wCName.Length; i++) {
                    if (char.IsDigit(AgentDtlResult.wCName[i])) {
                        ShowMessage(DialogType.Error, Lang.global_txtCName + Lang.global_txtInvalid);
                        return false;
                    }
                }
            }

            // Check wAuthIdentity
            if (AgentDtlResult.wType == "AUTH" && string.IsNullOrEmpty(AgentDtlResult.wAuthIdentity)) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing + " - " + Lang.wAuthIdentity);
                return false;
            }

            // Check wAuRemarkValue
            if (AgentDtlResult.wType == "AUTH" && AgentExtResult.wAuRemarkValue != null && AgentExtResult.wAuRemarkValue.Length > 15) {
                ShowMessage(DialogType.Error, Lang.msgRemarkMaxLength15);
                return false;
            }

            if (AgentDtlResult.wType == "AGENT" || AgentDtlResult.wType == "AUTH") {
                foreach (var item in UcTelVM.TelData) {
                    SMSTelModel _stm = new SMSTelModel();
                    _stm = item as SMSTelModel;
                    if (_stm.SMS_GRP_ACCOUNT == 'T'
                        && _stm.SMS_GRP_AGENTUPD == 'T'
                        && _stm.SMS_GRP_COMMISSION == 'T'
                        && _stm.SMS_GRP_BOOKING == 'T'
                        && _stm.SMS_GRP_EXPENSE == 'T' && _stm.SMS_GRP_IOU == 'T'
                        && _stm.SMS_GRP_OTHER == 'T' && _stm.SMS_GRP_PROMO == 'T'
                        && _stm.SMS_GRP_ROLLING == 'T' && _stm.SMS_GRP_STORE == 'T'
                        && _stm.SMS_GRP_MTHINT == 'T' && _stm.SMS_GRP_TELEBET == 'T'
                        ) {
                        (item as SMSTelModel).SMS_GRP_ACCOUNT = 'A';
                    }

                }
            }

            if (AgentDtlResult.wType == "AGENT") {
                ////2018-09-19 OP#21863,編輯戶口內聯絡資料設定,戶口狀態要為有效一定需要輸入電話和SMS電話
                //if (AgentDtlResult.wStatus == 'A' && (UcTelVM.TelData.Count() == 0 || UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count == 0)) {
                //    ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.msgErrMustAddTelWhenStatusFromIsActive);

                //    return false;

                //}

                if (!__isCategoryInActiveWhiteList) {//OP#33146-->2.加入"不活躍戶口" whitelist功能 (不會變不活躍的list),即是WhiteList不需要check
                    //2018-11-20 OP#23707,沒有電話號碼自動变不活躍，填入電話變為活躍
                    if (AgentDtlResult.wStatus == 'A' && (UcTelVM.TelData.Count() == 0 || UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count == 0)) {
                        if (MessageBox.Show(Lang.msgDiaOrSmsNumEmpty, "", MessageBoxButton.YesNo) == MessageBoxResult.No) {
                            return false;
                        } else {
                            AgentDtlResult.wStatus = 'I';
                        }
                    }
                    //else if (__orgStatus == 'I' && AgentDtlResult.wStatus == 'I' && (UcTelVM.TelData.Count() > 0 && UcTelInputVM.InputDataList != null && UcTelInputVM.InputDataList.Count > 0)) {
                    //    AgentDtlResult.wStatus = 'A';
                    //}
                }
            }


            // 鉅星新戶口格式
            if (
                 (IsNewFormatAgentCodeLineGrpVList != null) && IsNew &&
                 AgentDtlResult.wLineGrp == "V" && AgentDtlResult.wType == "AGENT") {
                Regex rg_numeric = new Regex("[0-9]");
                Regex rg_alpha = new Regex("[A-Z]");
                MatchCollection mc_numeric;
                MatchCollection mc_alpha;
                string _code = "";
                bool _isValidAgentCodeFormat;
                int _level = 0;
                _isValidAgentCodeFormat = true;
                _code = AgentDtlResult.wGroupNo.ToUpper();
                AgentDtlResult.wGroupNo = _code;
                _level = AgentDtlResult.wAgentLevel;

                /*
                    鉅星新戶口格式 update as 2016/08/26
                    Group No: 第1個位必須是 V, 後面必須是3個數字

                    Agent No: 第2層必須是英文
                              第3層之後, 第1個位必須是英文[ A - Z ], 同最少要有1個數字
                */

                // Check Group No
                if (string.IsNullOrEmpty(_code))
                    _isValidAgentCodeFormat = false;
                else if (!Regex.IsMatch(_code, @"V[0-9][0-9][0-9]$"))                                               // Check 最左手面第一個位必須是 V
                    _isValidAgentCodeFormat = false;

                // Check Agent No
                if (_level == 2) {
                    if (!Regex.IsMatch(AgentDtlResult.wAgentNo, @"^[A-Z]*$"))
                        _isValidAgentCodeFormat = false;
                } else if (_level >= 3) {
                    if (rg_alpha.Matches(AgentDtlResult.wAgentNo.Substring(0, 1).ToUpper()).Count == 0) {
                        _isValidAgentCodeFormat = false;
                        ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.msgBeginAgentNoMustBeAlpha);        //下線編號開始必須是英文字
                        return false;
                    }

                    if (!Regex.IsMatch(AgentDtlResult.wAgentNo, @"(^[A-Z])(?=[^0-9]*[0-9])\w+\Z"))
                        _isValidAgentCodeFormat = false;
                }

                if (!_isValidAgentCodeFormat) {
                    ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.wAgentCode + " (" + AgentDtlResult.wLineGrp + " " + Lang.txtLineGrp + ")");
                    return false;
                }

                // Check Agent Code old
                if (string.IsNullOrEmpty(AgentDtlResult.wAgentCode_Old)) {
                    ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.txtAgentCodeOld + " " + Lang.global_txtInvalid);
                    return false;
                }


                // Old ver.
                //if (_level >= 3) {
                //    if (string.IsNullOrEmpty(_code) || string.IsNullOrEmpty(AgentDtlResult.wAgentNo) ||
                //            _code.Length <= 3 ||
                //            Regex.IsMatch(_code, "[^0-9A-Za-z]")
                //            //|| Regex.IsMatch(AgentDtlResult.wAgentNo, "[^0-9]")
                //        )
                //        _isValidAgentCodeFormat = false;
                //    //2016-07-20 Lego
                //    else if (rg_alpha.Matches(AgentDtlResult.wAgentNo.Substring(0, 1).ToUpper()).Count == 0) {
                //        _isValidAgentCodeFormat = false;
                //        ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.msgBeginAgentNoMustBeAlpha);        //下線編號開始必須是英文字
                //        return false;
                //    }
                //    //下線開 must V005[A-Z]
                //    else if (!string.IsNullOrEmpty(__UpLvAgentGroupNo) && __UpLvAgentGroupNo.Substring(0, __UpLvAgentGroupNo.Length - 1).ToUpper() != _code.Substring(0, __UpLvAgentGroupNo.Length - 1).ToUpper()) {
                //        _isValidAgentCodeFormat = false;
                //        ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + string.Format(Lang.msgMustMatchUpLevelGroupNo, __UpLvAgentGroupNo));
                //        return false;
                //    }
                //    ////下線開 must V005[A - Z] ===> must A to Z
                //    //else if (!string.IsNullOrEmpty(__UpLvAgentGroupNo) && (_code.Length < __UpLvAgentGroupNo.Length || rg_alpha.Matches(_code.Substring(__UpLvAgentGroupNo.Length - 1, 1).ToUpper()).Count == 0)) {
                //    //    _isValidAgentCodeFormat = false;
                //    //    ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.msgMustAlpha_AfterUpLevelGroupNo);
                //    //    return false;
                //    //}
                //    else if (string.IsNullOrEmpty(AgentDtlResult.wAgentCode_Old)) {
                //        _isValidAgentCodeFormat = false;
                //        ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.txtAgentCodeOld + " " + Lang.global_txtInvalid + " " + Lang.emptyString);
                //        return false;
                //    } else {           // Format ===> [First 3 numeric string] + [Alpha String] + [wAgentNo 's numeric string) ]  e.g. 001VADBD1234657
                //        mc_numeric = rg_numeric.Matches(_code);
                //        mc_alpha = rg_alpha.Matches(_code);
                //        if (mc_numeric.Count == 0 || mc_alpha.Count == 0)                               // Not accept pure numeric or alpha chars
                //            _isValidAgentCodeFormat = false;
                //        // else if (rg_alpha.Matches(_code.Substring(_code.Length - 1, 1)).Count == 0)     // Check 最右手面必須是 [A-Z]
                //        //     _isValidAgentCodeFormat = false;
                //        else if (_code.Length < 3)                                                      // Check 長度必須3個或以上
                //            _isValidAgentCodeFormat = false;
                //        else if (_code.Substring(0, 1) != "V")                                          // Check 最左手面第一個位必須是 V
                //            _isValidAgentCodeFormat = false;
                //        //  else if (rg_numeric.Matches(_code.Substring(1, 1)).Count == 0)                  // Check 最左手面第二個開始1個位必須是 [0-9]
                //        //      _isValidAgentCodeFormat = false;
                //        else if (rg_numeric.Matches(_code.Substring(1, _code.Length - 1)).Count == 0)   // at least 1 numeric e.g. V1X, ......
                //            _isValidAgentCodeFormat = false;
                //    }
                //} else {
                //    if (string.IsNullOrEmpty(_code))
                //        _isValidAgentCodeFormat = false;
                //    else if (_code.Substring(0, 1) != "V")                                          // Check 最左手面第一個位必須是 V
                //        _isValidAgentCodeFormat = false;
                //    //else {           // Accept only pure alpha chars
                //    //    mc_numeric = rg_numeric.Matches(_code);
                //    //    mc_alpha = rg_alpha.Matches(_code);
                //    //    if (mc_numeric.Count > 0 || mc_alpha.Count == 0)
                //    //        _isValidAgentCodeFormat = false;
                //    //}
                //}

                //if (!_isValidAgentCodeFormat) {
                //    ShowMessage(DialogType.Error, Lang.msgInvalidData + " - " + Lang.wAgentCode + " (" + AgentDtlResult.wLineGrp + " " + Lang.txtLineGrp + ")");
                //    return false;
                //}
            }

            //Checking Tel-----------------------------------

            foreach (var item in UcTelVM.TelData) {
                if (item.wTel == null || !Regex.IsMatch(item.wTel, @"^\d+$")) {
                    ShowMessage(DialogType.Error, (string.IsNullOrEmpty(item.wTel) ? "" : item.wTel.ToString()) + " " + Lang.msgErrIncorrectPhoneFormat);
                    return false;
                }
            }


            foreach (var item in UcTelInputVM.InputDataList) {
                if (item.wTel == null || !Regex.IsMatch(item.wTel, @"^\d+$")) {
                    ShowMessage(DialogType.Error, (string.IsNullOrEmpty(item.wTel) ? "" : item.wTel.ToString()) + " " + Lang.msgErrIncorrectPhoneFormat);
                    return false;
                }
            }

            foreach (var item in UcTelInputVM.InputDataList) {
                if (item.wSMSGrpDisplay == "TEL_GRP_TEL" && item.TEL_GRP_TEL == 'T' && item.TEL_GRP_APP == 'T') {
                    ShowMessage(DialogType.Error, Lang.msgIVROrAPPCanNotBeNull);
                    return false;
                }
            }

            foreach (var item in UcTelInputVM.InputDataList) {
                if ((item.wDialCode == "852" && item.wTel.Length != 8) || (item.wDialCode == "86" && (item.wTel.Length != 7 && item.wTel.Length != 8 && item.wTel.Length != 11))) {
                    ShowMessage(DialogType.Error, Lang.msg_IncorrectLengthofTelNo);
                    return false;
                }
            }

            //----------------------------------------------

            if (__TelData.Count != UcTelVM.TelData.Count)
                __IsAuthNeeded = true;
            if (__SMSData.Count != UcTelVM.SMSData.Count)
                __IsAuthNeeded = true;
            if (__AppData.Count != UcTelVM.AppData.Count)
                __IsAuthNeeded = true;
            if (__SCSMSData.Count != UcTelVM.SCSMSData.Count)
                __IsAuthNeeded = true;
            if (__SMSCRMData != null && UcTelVM.SMSCRMData != null) {
                if (__SMSCRMData.Count != UcTelVM.SMSCRMData.Count)
                    __IsAuthNeeded = true;
            }
            if (__SMSEXPData != null && UcTelVM.SMSEXPData != null) {
                if (__SMSEXPData.Count != UcTelVM.SMSEXPData.Count)
                    __IsAuthNeeded = true;
            }
            if (__SMSInputDataList != null && UcTelInputVM.InputDataList != null) {
                if (__SMSInputDataList.Count != UcTelInputVM.InputDataList.Count)
                    __IsAuthNeeded = true;
            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __TelData.Count; i++) {
                    if (!__TelData[i].wDialCode.Equals((UcTelVM.TelData[i] as SMSTelModel).wDialCode) ||
                        !__TelData[i].wSeq.Equals((UcTelVM.TelData[i] as SMSTelModel).wSeq) ||
                        !__TelData[i].wTel.Equals((UcTelVM.TelData[i] as SMSTelModel).wTel) ||
                        !__TelData[i].SMS_GRP_ACCOUNT.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_ACCOUNT) ||
                        !__TelData[i].SMS_GRP_AGENTUPD.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_AGENTUPD) ||
                        !__TelData[i].SMS_GRP_COMMISSION.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_COMMISSION) ||
                        !__TelData[i].SMS_GRP_BOOKING.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_BOOKING) ||
                        !__TelData[i].SMS_GRP_EXPENSE.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_EXPENSE) ||
                        !__TelData[i].SMS_GRP_IOU.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_IOU) ||
                        !__TelData[i].SMS_GRP_OTHER.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_OTHER) ||
                        !__TelData[i].SMS_GRP_PROMO.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_PROMO) ||
                        !__TelData[i].SMS_GRP_ROLLING.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_ROLLING) ||
                        !__TelData[i].SMS_GRP_STORE.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_STORE) ||
                        !__TelData[i].SMS_GRP_MTHINT.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_MTHINT) ||
                        !__TelData[i].SMS_GRP_TELEBET.Equals((UcTelVM.TelData[i] as SMSTelModel).SMS_GRP_TELEBET) ||
                        !__TelData[i].wCountryCode.Equals((UcTelVM.TelData[i] as SMSTelModel).wCountryCode)
                        ) {
                        __IsAuthNeeded = true;
                        break;
                    }
                }
            }
            if (!__IsAuthNeeded) {
                for (int i = 0; i < __SMSData.Count; i++) {
                    if (UcTelVM.SMSData[i] != null &&
                        (!__SMSData[i].wSMSGrp.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
                        !__SMSData[i].wStatus.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wStatus) ||
                        !__SMSData[i].wOutputType.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
                        !__SMSData[i].wAgentCodeIn.Equals((UcTelVM.SMSData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn) ||
                        !ParamIn.bActionType.Equals(ActionType.INSERT))) {

                        __IsAuthNeeded = true;
                        break;
                    }
                }
            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __AppData.Count; i++) {
                    if (UcTelVM.AppData[i] != null &&
                       (!__AppData[i].wSMSGrp.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
                        !__AppData[i].wStatus.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wStatus) ||
                        !__AppData[i].wOutputType.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
                        !__AppData[i].wAgentCodeIn.Equals((UcTelVM.AppData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn) ||
                        !ParamIn.bActionType.Equals(ActionType.INSERT))) {
                        __IsAuthNeeded = true;
                        break;
                    }
                }

            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __SCSMSData.Count; i++) {
                    if (UcTelVM.SCSMSData[i] != null &&
                       (!__SCSMSData[i].wSMSGrp.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wSMSGrp) ||
                        !__SCSMSData[i].wStatus.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wStatus) ||
                        !__SCSMSData[i].wOutputType.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wOutputType)) && (
                        !__SCSMSData[i].wAgentCodeIn.Equals((UcTelVM.SCSMSData[i] as GetUsrSMSGroupSetResult).wAgentCodeIn) ||
                        !ParamIn.bActionType.Equals(ActionType.INSERT))) {
                        __IsAuthNeeded = true;
                        break;
                    }
                }

            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __SMSCRMData.Count; i++) {
                    if (UcTelVM.SMSCRMData[i] != null &&
                        (!__SMSCRMData[i].wTemplateType.Equals((UcTelVM.SMSCRMData[i] as GetCRMAgentSMSPreferenceResult).wTemplateType) ||
                        !__SMSCRMData[i].wStatus.Equals((UcTelVM.SMSCRMData[i] as GetCRMAgentSMSPreferenceResult).wStatus)) && (
                        !ParamIn.bActionType.Equals(ActionType.INSERT))) {

                        __IsAuthNeeded = true;
                        break;
                    }
                }
            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __SMSEXPData.Count; i++) {
                    if (UcTelVM.SMSEXPData[i] != null &&
                        (!__SMSEXPData[i].wTemplateType.Equals((UcTelVM.SMSEXPData[i] as GetCRMAgentSMSPreferenceResult).wTemplateType) ||
                        !__SMSEXPData[i].wStatus.Equals((UcTelVM.SMSEXPData[i] as GetCRMAgentSMSPreferenceResult).wStatus)) && (
                        !ParamIn.bActionType.Equals(ActionType.INSERT))) {

                        __IsAuthNeeded = true;
                        break;
                    }
                }
            }

            if (!__IsAuthNeeded) {
                for (int i = 0; i < __SMSInputDataList.Count; i++) {
                    if (UcTelInputVM.InputDataList[i] != null &&
                        (!__SMSInputDataList[i].wTel.Equals(UcTelInputVM.InputDataList[i].wTel) ||
                        !__SMSInputDataList[i].wSMSGrp.Equals(UcTelInputVM.InputDataList[i].wSMSGrp) ||
                        !__SMSInputDataList[i].wDialCode.Equals(UcTelInputVM.InputDataList[i].wDialCode) ||
                        !__SMSInputDataList[i].wSeq.Equals(UcTelInputVM.InputDataList[i].wSeq))

                        ) {

                        __IsAuthNeeded = true;
                        break;
                    }
                }

            }

            if (AgentExtResult.wSunAppTransferLimit > 5000000) {
                ShowMessage(DialogType.Error, Lang.msgSunAppTransferLimitError);
                return false;
            }

            // OP#32910, 修改所有值都要加入二次授權
            __IsAuthNeeded = true;

            if (!__IsAuthNeeded) {
                Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE }, ViewModelCode.AGENTMEMBERCARDOTHER);
                __IsAuthNeeded = false;
                return false;
            }

            if (!Check_AgentNickname(AgentDtlResult.wNickName)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nickname_Error);
                return false;
            }

            GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
            if (!string.IsNullOrEmpty(_oldAgent.wNationality) && string.IsNullOrEmpty(AgentDtlResult.wNationality)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nationality_Error);
                return false;
            }

            if (AgentExtResult_ORG != null) {
                if (UcNationVM.EnteredCountry.wCountryCode == "CHN" && !string.IsNullOrEmpty(AgentExtResult_ORG.wProvinceCode) && string.IsNullOrEmpty(UcNationVM.EnteredProvince.wCountryCode)) {
                    ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                    return false;
                }
            } else {
                if (UcNationVM.EnteredCountry.wCountryCode == "CHN" && string.IsNullOrEmpty(UcNationVM.EnteredProvince.wCountryCode)) {
                    ShowMessage(DialogType.Error, Lang.msgAgent_Province_Error);
                    return false;
                }
            }

            if (AgentExtResult.wProfessionCode == "OTHERS" && string.IsNullOrEmpty(AgentExtResult.wProfessionRemark)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wOccupation + Lang.global_txtRemark);
                return false;
            }

            if (AgentExtResult.wSourceOfFundCode == "OTHERS" && string.IsNullOrEmpty(AgentExtResult.wSourceOfFundRemark)) {
                ShowMessage(DialogType.Error, Lang.global_msgMissData + ": " + Lang.wSourceOfFund_Roli + Lang.global_txtRemark);
                return false;
            }

            //2020-03-10 OP#37134, 是否check黑名單
            _IsCheckBlackListTran = CheckBlackListTran(AgentDtlResult.wCName, AgentDtlResult.wIDNo, AgentDtlResult.wBirthDate);
            if (PageActionType == ActionType.INSERT && !_IsCheckBlackListTran) {
                return LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, "CREATE_ACCOUNT", "", null, AgentDtlResult.wCName, AgentDtlResult.wIDNo, AgentDtlResult.wBirthDate);
            }

            if (!__isNew) {
                Check_ActionCodeProcess("LOGCHANGE", new ModelBase() { bActionType = ActionType.UPDATE }, ViewModelCode.AGENTDTL);
                return false;
            } else {
                return base.Before_SaveCommand();
            }
        }

        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();
        }

        public bool IsNew { get { return __isNew; } set { Set(() => IsNew, ref __isNew, value); } }


        //tbAgentNo
        private bool __AgentNoEnabled = false;

        public bool AgentNoEnabled { get { return __AgentNoEnabled; } set { Set(() => AgentNoEnabled, ref __AgentNoEnabled, value); } }
        private Visibility __AgentNoVisibility;
        public Visibility AgentNoVisibility { get { return __AgentNoVisibility; } set { Set(() => AgentNoVisibility, ref __AgentNoVisibility, value); } }

        //tbGroupNo
        private bool __GroupNoEnabled = false;

        public bool GroupNoEnabled { get { return __GroupNoEnabled; } set { Set(() => GroupNoEnabled, ref __GroupNoEnabled, value); } }
        private Visibility __GroupNoVisibility = Visibility.Collapsed;
        public Visibility GroupNoVisibility { get { return __GroupNoVisibility; } set { Set(() => GroupNoVisibility, ref __GroupNoVisibility, value); } }

        //spAgentCodeOld
        private Visibility __AgentCodeOldVisibility = Visibility.Collapsed;

        public Visibility AgentCodeOldVisibility { get { return __AgentCodeOldVisibility; } set { Set(() => AgentCodeOldVisibility, ref __AgentCodeOldVisibility, value); } }

        private Visibility __IsShowAgentContract;
        public Visibility IsShowAgentContract { get { return __IsShowAgentContract; } set { Set(() => IsShowAgentContract, ref __IsShowAgentContract, value); } }

        //tbAgentCode_Old
        private bool __AgentCode_OldEnabled = false;

        public bool AgentCode_OldEnabled { get { return __AgentCode_OldEnabled; } set { Set(() => AgentCode_OldEnabled, ref __AgentCode_OldEnabled, value); } }

        #region  如果佢Login係JD線的話, edit戶口只可以改紅圈的地方, 其他只可以睇. 20170602
        private bool _IsEnabledBasicInfoA = true;
        public bool IsEnabledBasicInfoA {
            get { return _IsEnabledBasicInfoA; }
            set { Set(() => IsEnabledBasicInfoA, ref _IsEnabledBasicInfoA, value); }
        }

        private bool _IsEnabledBasicInfoB = true;
        public bool IsEnabledBasicInfoB {
            get { return _IsEnabledBasicInfoB; }
            set { Set(() => IsEnabledBasicInfoB, ref _IsEnabledBasicInfoB, value); }
        }


        private bool _IsEnabledAccountType = true;
        public bool IsEnabledAccountType {
            get { return _IsEnabledAccountType; }
            set { Set(() => IsEnabledAccountType, ref _IsEnabledAccountType, value); }
        }

        private bool _IsEnabledWrittenLang = true;
        public bool IsEnabledWrittenLang {
            get { return _IsEnabledWrittenLang; }
            set { Set(() => IsEnabledWrittenLang, ref _IsEnabledWrittenLang, value); }
        }


        private bool _IsEnabledContactMethod = true;
        public bool IsEnabledContactMethod {
            get { return _IsEnabledContactMethod; }
            set { Set(() => IsEnabledContactMethod, ref _IsEnabledContactMethod, value); }
        }


        private bool _IsEnabledVisBasicInfoC = true;
        public bool IsEnabledVisBasicInfoC {
            get { return _IsEnabledVisBasicInfoC; }
            set { Set(() => IsEnabledVisBasicInfoC, ref _IsEnabledVisBasicInfoC, value); }
        }


        private bool _IsEnabledForAgent = true;
        public bool IsEnabledForAgent {
            get { return _IsEnabledForAgent; }
            set { Set(() => IsEnabledForAgent, ref _IsEnabledForAgent, value); }
        }


        private bool _IsEnabledIntroducerStaff = true;
        public bool IsEnabledIntroducerStaff {
            get { return _IsEnabledIntroducerStaff; }
            set { Set(() => IsEnabledIntroducerStaff, ref _IsEnabledIntroducerStaff, value); }
        }

        private bool _IsEnabledEmail = true;
        public bool IsEnabledEmail {
            get { return _IsEnabledEmail; }
            set { Set(() => IsEnabledEmail, ref _IsEnabledEmail, value); }
        }

        private bool _IsEnabledSMS_Remark = true;
        public bool IsEnabledSMS_Remark {
            get { return _IsEnabledSMS_Remark; }
            set { Set(() => IsEnabledSMS_Remark, ref _IsEnabledSMS_Remark, value); }
        }


        private bool _IsEnabledQQ = true;
        public bool IsEnabledQQ {
            get { return _IsEnabledQQ; }
            set { Set(() => IsEnabledQQ, ref _IsEnabledQQ, value); }
        }

        private bool _IsEnabledWeChat = true;
        public bool IsEnabledWeChat {
            get { return _IsEnabledWeChat; }
            set { Set(() => IsEnabledWeChat, ref _IsEnabledWeChat, value); }
        }


        private bool _IsEnabledOtherB = true;
        public bool IsEnabledOtherB {
            get { return _IsEnabledOtherB; }
            set { Set(() => IsEnabledOtherB, ref _IsEnabledOtherB, value); }
        }


        private bool _IsEnabledOtherC = true;
        public bool IsEnabledOtherC {
            get { return _IsEnabledOtherC; }
            set { Set(() => IsEnabledOtherC, ref _IsEnabledOtherC, value); }
        }

        private bool _IsEnabledOtherD = true;
        public bool IsEnabledOtherD {
            get { return _IsEnabledOtherD; }
            set { Set(() => IsEnabledOtherD, ref _IsEnabledOtherD, value); }
        }


        private bool _IsEnabledOtherE = true;
        public bool IsEnabledOtherE {
            get { return _IsEnabledOtherE; }
            set { Set(() => IsEnabledOtherE, ref _IsEnabledOtherE, value); }
        }

        private bool _IsEnabledOtherF = true;
        public bool IsEnabledOtherF {
            get { return _IsEnabledOtherF; }
            set { Set(() => IsEnabledOtherF, ref _IsEnabledOtherF, value); }
        }


        private bool _IsEnabledRelEmpBySunGroup = true;
        public bool IsEnabledRelEmpBySunGroup {
            get { return _IsEnabledRelEmpBySunGroup; }
            set { Set(() => IsEnabledRelEmpBySunGroup, ref _IsEnabledRelEmpBySunGroup, value); }
        }


        private bool _IsEnabledOtherG = true;
        public bool IsEnabledOtherG {
            get { return _IsEnabledOtherG; }
            set { Set(() => IsEnabledOtherG, ref _IsEnabledOtherG, value); }
        }

        private bool _IsEnabledEffectYearMth = true;
        public bool IsEnabledEffectYearMth {
            get { return _IsEnabledEffectYearMth; }
            set { Set(() => IsEnabledEffectYearMth, ref _IsEnabledEffectYearMth, value); }
        }


        private bool _IsEnabledUcPhotoVM1 = true;
        public bool IsEnabledUcPhotoVM1 {
            get { return _IsEnabledUcPhotoVM1; }
            set { Set(() => IsEnabledUcPhotoVM1, ref _IsEnabledUcPhotoVM1, value); }
        }

        private bool _IsEnabledUcPhotoVM2 = true;
        public bool IsEnabledUcPhotoVM2 {
            get { return _IsEnabledUcPhotoVM2; }
            set { Set(() => IsEnabledUcPhotoVM2, ref _IsEnabledUcPhotoVM2, value); }
        }

        private bool _IsEnabledUcPhotoVM4 = true;
        public bool IsEnabledUcPhotoVM4 {
            get { return _IsEnabledUcPhotoVM4; }
            set { Set(() => IsEnabledUcPhotoVM4, ref _IsEnabledUcPhotoVM4, value); }
        }

        private bool _IsEnabledUcPhotoVM6 = true;
        public bool IsEnabledUcPhotoVM6 {
            get { return _IsEnabledUcPhotoVM6; }
            set { Set(() => IsEnabledUcPhotoVM6, ref _IsEnabledUcPhotoVM6, value); }
        }

        private bool _IsEnabledOtherPanel = true;
        public bool IsEnabledOtherPanel {
            get { return _IsEnabledOtherPanel && IsEnabledCageUpdate; }
            set { Set(() => IsEnabledOtherPanel, ref _IsEnabledOtherPanel, value); }
        }

        private bool _IsEnabledCageUpdate = false;
        public bool IsEnabledCageUpdate {
            get { return _IsEnabledCageUpdate; }
            set {
                Set(() => IsEnabledCageUpdate, ref _IsEnabledCageUpdate, value);
                UcTelVM.IsEnabledCageUpdate = IsEnabledCageUpdate;
                RaisePropertyChanged("IsEnabledOtherPanel");
            }
        }

        #endregion

        //spShowAgentCode
        private Visibility __ShowAgentCodeVisibility = Visibility.Collapsed;

        public Visibility ShowAgentCodeVisibility { get { return __ShowAgentCodeVisibility; } set { Set(() => ShowAgentCodeVisibility, ref __ShowAgentCodeVisibility, value); } }

        //spIVRButtons
        private Visibility __IVRButtonsVisibility = Visibility.Visible;

        public Visibility IVRButtonsVisibility { get { return __IVRButtonsVisibility; } set { Set(() => IVRButtonsVisibility, ref __IVRButtonsVisibility, value); } }

        //btnChangeIVRPwd
        private Visibility __ChangeIVRPwdVisibility = Visibility.Visible;

        public Visibility ChangeIVRPwdVisibility { get { return __ChangeIVRPwdVisibility; } set { Set(() => ChangeIVRPwdVisibility, ref __ChangeIVRPwdVisibility, value); } }

        //btnNewUnderAgent,btnNewAuthorize
        private Visibility __UnderAgentAndAuthorizeButtonsVisibility = Visibility.Visible;

        public Visibility UnderAgentAndAuthorizeButtonsVisibility { get { return __UnderAgentAndAuthorizeButtonsVisibility; } set { Set(() => UnderAgentAndAuthorizeButtonsVisibility, ref __UnderAgentAndAuthorizeButtonsVisibility, value); } }

        //btnSMS
        private Visibility __SMSButtonVisibility = Visibility.Collapsed;

        public Visibility SMSButtonVisibility { get { return __SMSButtonVisibility; } set { Set(() => SMSButtonVisibility, ref __SMSButtonVisibility, value); } }

        //cbMembership, tbMembership
        private Visibility __MembershipVisibility = Visibility.Collapsed;

        public Visibility MembershipVisibility { get { return __MembershipVisibility; } set { Set(() => MembershipVisibility, ref __MembershipVisibility, value); } }

        //chkSmsTelSingleRoom
        private Visibility __SmsTelSingleRoomVisibility = Visibility.Collapsed;

        public Visibility SmsTelSingleRoomVisibility { get { return __SmsTelSingleRoomVisibility; } set { Set(() => SmsTelSingleRoomVisibility, ref __SmsTelSingleRoomVisibility, value); } }

        //spContractNo
        private Visibility __ContractNoVisibility = Visibility.Collapsed;

        public Visibility ContractNoVisibility { get { return __ContractNoVisibility; } set { Set(() => ContractNoVisibility, ref __ContractNoVisibility, value); } }

        //spCrContractNo
        private Visibility __CrContractNoVisibility = Visibility.Collapsed;

        public Visibility CrContractNoVisibility { get { return __CrContractNoVisibility; } set { Set(() => CrContractNoVisibility, ref __CrContractNoVisibility, value); } }

        //spFormNumber
        private Visibility __FormNumberVisibility = Visibility.Collapsed;

        public Visibility FormNumberVisibility { get { return __FormNumberVisibility; } set { Set(() => FormNumberVisibility, ref __FormNumberVisibility, value); } }

        public Visibility VisAgentJunket { get { return !__isNew && AgentDtlResult != null && AgentDtlResult.wType == "AGENT" ? Visibility.Visible : Visibility.Collapsed; } }

        //btnCreateBTMCard
        private Visibility __ChangeCreateBTMCardVisibility = Visibility.Visible;

        public Visibility ChangeCreateBTMCardVisibility { get { return __ChangeCreateBTMCardVisibility; } set { Set(() => ChangeCreateBTMCardVisibility, ref __ChangeCreateBTMCardVisibility, value); } }

        //btnCreateAgentExtMembership
        private Visibility __VisAddEditAgentExtMembership = Visibility.Visible;
        public Visibility VisAddEditAgentExtMembership { get { return __VisAddEditAgentExtMembership; } set { Set(() => VisAddEditAgentExtMembership, ref __VisAddEditAgentExtMembership, value); } }

        // Print AccAppForm
        private Visibility __ChangePrintAccAppFormVisibility = Visibility.Collapsed;

        public Visibility ChangePrintAccAppFormVisibility { get { return __ChangePrintAccAppFormVisibility; } set { Set(() => ChangePrintAccAppFormVisibility, ref __ChangePrintAccAppFormVisibility, value); } }

        // Print AccQueForm
        private Visibility __ChangePrintAccQueFormVisibility = Visibility.Collapsed;

        public Visibility ChangePrintAccQueFormVisibility { get { return __ChangePrintAccQueFormVisibility; } set { Set(() => ChangePrintAccQueFormVisibility, ref __ChangePrintAccQueFormVisibility, value); } }

        // Detail Address
        private Visibility __ChangeDetailAddressVisibility = Visibility.Collapsed;
        public Visibility ChangeDetailAddressVisibility { get { return __ChangeDetailAddressVisibility; } set { Set(() => ChangeDetailAddressVisibility, ref __ChangeDetailAddressVisibility, value); } }

        //btnAgentSMSMessageSet
        private Visibility __VisAddEditAgentSMSMessageSet = Visibility.Collapsed;
        public Visibility VisAddEditAgentSMSMessageSet {
            get {
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "AGENTSMSMESSAGE" && q.wActionType != "MENU").Any()) {
                    __VisAddEditAgentSMSMessageSet = Visibility.Visible;
                }
                return __VisAddEditAgentSMSMessageSet;
            }
            set { Set(() => VisAddEditAgentSMSMessageSet, ref __VisAddEditAgentSMSMessageSet, value); }
        }

        //btnAgentSMSMessageWithTelSet
        private Visibility __VisAddEditAgentSMSMessageWithTelSet = Visibility.Collapsed;
        public Visibility VisAddEditAgentSMSMessageWithTelSet {
            get {
                if (LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "AGENTSMSMESSAGEWITHTEL" && q.wActionType != "MENU").Any()) {
                    __VisAddEditAgentSMSMessageWithTelSet = Visibility.Visible;
                }
                return __VisAddEditAgentSMSMessageWithTelSet;
            }
            set { Set(() => VisAddEditAgentSMSMessageWithTelSet, ref __VisAddEditAgentSMSMessageWithTelSet, value); }
        }


        //rbYes,rbNo
        private bool __HasRelation;

        public bool HasRelation { get { return __HasRelation; } set { Set(() => HasRelation, ref __HasRelation, value); } }

        private string __wRelation;

        public string wRelation {
            get { return __wRelation; }
            set {
                Set(() => wRelation, ref __wRelation, value);
                HasRelation = wRelation == "F" ? false : true;
                if (wRelation == "F") {
                    AgentDtlResult.wRelation = "";
                    AgentDtlResult.wRelativeDepartment = "";
                    AgentDtlResult.wRelativeName = "";
                }
            }
        }

        //btnEditIOUContractNo
        private Visibility __EditIOUContractNoVisibility = Visibility.Visible;

        public Visibility EditIOUContractNoVisibility { get { return __EditIOUContractNoVisibility; } set { Set(() => ContractNoVisibility, ref __EditIOUContractNoVisibility, value); } }

        //btnEditCrContractNo
        private Visibility __EditCrContractNoVisibility = Visibility.Visible;

        public Visibility EditCrContractNoVisibility { get { return __EditCrContractNoVisibility; } set { Set(() => CrContractNoVisibility, ref __EditCrContractNoVisibility, value); } }

        //ucRelatedAgent
        private Visibility __RelatedAgentVisibility = Visibility.Visible;

        public Visibility RelatedAgentVisibility { get { return __RelatedAgentVisibility; } set { Set(() => RelatedAgentVisibility, ref __RelatedAgentVisibility, value); } }

        private Visibility __VisAgentRelate = Visibility.Collapsed;

        public Visibility VisAgentRelate { get { return __VisAgentRelate; } set { Set(() => VisAgentRelate, ref __VisAgentRelate, value); } }

        private bool __IsEnabledSpecialCreateAcct = false;

        public bool IsEnabledSpecialCreateAcct { get { return __IsEnabledSpecialCreateAcct; } set { Set(() => IsEnabledSpecialCreateAcct, ref __IsEnabledSpecialCreateAcct, value); } }


        private UcAgentViewModel __ucAgentCdVM1;

        public UcAgentViewModel UcAgentCdVM1 {
            get {
                //Load when using control
                if (__ucAgentCdVM1 == null) {
                    __ucAgentCdVM1 = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM1.wAgentCodeText = Lang.wRelatedAgentCodeIn;
                    __ucAgentCdVM1.IsShowAgentRemark = false;
                }
                return __ucAgentCdVM1;
            }
        }



        private UcAgentViewModel __ucAgentCdVM2;

        public UcAgentViewModel UcAgentCdVM2 {
            get {
                //Load when using control
                if (__ucAgentCdVM2 == null) {
                    __ucAgentCdVM2 = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM2.wAgentCodeText = Lang.wIntroducerCodeIn + " 1";
                    __ucAgentCdVM2.IsShowAgentRemark = false;
                }
                return __ucAgentCdVM2;
            }
        }

        private UcAgentViewModel __ucAgentCdVM3;

        public UcAgentViewModel UcAgentCdVM3 {
            get {
                //Load when using control
                if (__ucAgentCdVM3 == null) {
                    __ucAgentCdVM3 = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM3.wAgentCodeText = Lang.wIntroducerCodeIn + " 2";
                    __ucAgentCdVM3.IsShowAgentRemark = false;
                }
                return __ucAgentCdVM3;
            }
        }


        private UcAgentReferrerViewModel __UcAgentReferrerCdVM;

        public UcAgentReferrerViewModel UcAgentReferrerCdVM {
            get {
                //Load when using control
                if (__UcAgentReferrerCdVM == null) {
                    __UcAgentReferrerCdVM = new RollsMary.Base.ViewModel.UserControls.UcAgentReferrerViewModel();
                    __UcAgentReferrerCdVM.ReferrerNoText = Lang.wReferrer;
                }
                return __UcAgentReferrerCdVM;
            }
        }


        private UcPhotoViewModel _ucPhotoVM1;

        public UcPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.IsUseWaterMark = true;
                    _ucPhotoVM1.IsAutoSave = true;
                }
                return _ucPhotoVM1;
            }
        }


        private UcPhotoViewModel _ucPhotoVM2;

        public UcPhotoViewModel UcPhotoVM2 {
            get {
                if (_ucPhotoVM2 == null) {
                    _ucPhotoVM2 = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PASSPORT.ToString(), true);
                    _ucPhotoVM2.borderThickness = 0;
                    _ucPhotoVM2.IsUseWaterMark = true;
                    _ucPhotoVM2.IsAutoSave = true;
                }
                return _ucPhotoVM2;
            }
        }


        private UcPhotoViewModel _ucPhotoVM3;

        public UcPhotoViewModel UcPhotoVM3 {
            get {
                if (_ucPhotoVM3 == null) {
                    _ucPhotoVM3 = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM3.borderThickness = 0;
                    _ucPhotoVM3.IsUseWaterMark = true;
                    _ucPhotoVM3.IsAutoSave = true;
                }
                return _ucPhotoVM3;
            }
        }


        private UcPhotoViewModel _ucPhotoVM4;

        public UcPhotoViewModel UcPhotoVM4 {
            get {
                if (_ucPhotoVM4 == null) {
                    _ucPhotoVM4 = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.AGENT.ToString(), "mAgent", null, FileType.APPLICATION.ToString(), true);
                    _ucPhotoVM4.borderThickness = 0;
                    _ucPhotoVM4.IsUseWaterMark = true;
                    _ucPhotoVM4.IsAutoSave = true;
                }
                return _ucPhotoVM4;
            }
        }


        private UcPhotoViewModel _ucPhotoVM5;

        public UcPhotoViewModel UcPhotoVM5 {
            get {
                if (_ucPhotoVM5 == null) {
                    _ucPhotoVM5 = new UcPhotoViewModel(Lang.txtUploadSignature, FileCategory.AGENT.ToString(), "mAgent", null, FileType.SIGNATURE.ToString(), true);
                    _ucPhotoVM5.borderThickness = 0;
                    _ucPhotoVM5.IsUseWaterMark = true;
                    _ucPhotoVM5.IsAutoSave = true;
                }
                return _ucPhotoVM5;
            }
        }

        private UcPhotoViewModel _ucPhotoVM6;

        public UcPhotoViewModel UcPhotoVM6 {
            get {
                if (_ucPhotoVM6 == null) {
                    _ucPhotoVM6 = new UcPhotoViewModel(Lang.txtWeChatQR, FileCategory.AGENT.ToString(), "mAgent", null, FileType.WeChat.ToString(), true);
                    _ucPhotoVM6.borderThickness = 0;
                    _ucPhotoVM6.IsUseWaterMark = true;
                    _ucPhotoVM6.IsAutoSave = true;
                }
                return _ucPhotoVM6;
            }
        }

        private UcTelViewModel __UcTelVM;

        public UcTelViewModel UcTelVM {
            get {
                if (__UcTelVM == null) {
                    __UcTelVM = new UcTelViewModel();
                    __UcTelVM.PropertyChanged += UcTelVM_PropertyChanged;
                }
                return __UcTelVM;
            }
        }

        private ObservableCollection<dynamic> __MTBTelData;
        public ObservableCollection<dynamic> MTBTelData {
            get { return __MTBTelData; }
            set { Set(() => MTBTelData, ref __MTBTelData, value); }
        }


        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private UcNationViewModel __UcNationVM;

        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationVM;

            }
        }
        private UcTelInputViewModel __UcTelInputVM;

        public UcTelInputViewModel UcTelInputVM {
            get {
                if (__UcTelInputVM == null) {
                    __UcTelInputVM = new UcTelInputViewModel();
                }
                return __UcTelInputVM;
            }
        }

        #region Name Card
        private UcNameCardViewModel __UcNameCardVM;

        public UcNameCardViewModel UcNameCardVM {
            get {
                if (__UcNameCardVM == null) {
                    __UcNameCardVM = new UcNameCardViewModel() {
                        wRefTable = "mAgent"
                    };
                }
                return __UcNameCardVM;
            }
        }
        #endregion

        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                //if (_agentDtlResult == null) {
                //    _agentDtlResult = new GetAgent_ByKeyResult();
                //    _agentDtlResult.PropertyChanged += AgentDtlResult_PropertyChanged;
                //}
                return _agentDtlResult;
            }
            set {
                if (_agentDtlResult != null)
                    _agentDtlResult.PropertyChanged -= AgentDtlResult_PropertyChanged;

                Set(() => AgentDtlResult, ref _agentDtlResult, value);

                if (_agentDtlResult != null)
                    _agentDtlResult.PropertyChanged += AgentDtlResult_PropertyChanged;

            }
        }

        private GetAgent_ByKeyResult _agentDtlResult_ORG;

        public GetAgent_ByKeyResult AgentDtlResult_ORG {
            get {
                return _agentDtlResult_ORG;
            }
            set {
                Set(() => AgentDtlResult_ORG, ref _agentDtlResult_ORG, value);
            }
        }


        private GetAgentExtByAgentCodeInResult _agentExtResult = new GetAgentExtByAgentCodeInResult();

        public GetAgentExtByAgentCodeInResult AgentExtResult {
            get {
                //if (_agentExtResult == null) {
                //    _agentExtResult = new GetAgentExtByAgentCodeInResult();
                //    _agentExtResult.PropertyChanged += AgentExtResult_PropertyChanged;
                //}
                return _agentExtResult;
            }
            set {
                if (_agentExtResult != null)
                    _agentExtResult.PropertyChanged -= AgentExtResult_PropertyChanged;

                Set(() => AgentExtResult, ref _agentExtResult, value);

                if (_agentExtResult != null)
                    _agentExtResult.PropertyChanged += AgentExtResult_PropertyChanged;
            }

        }

        private GetAgentExtByAgentCodeInResult _agentExtResult_ORG;

        public GetAgentExtByAgentCodeInResult AgentExtResult_ORG {
            get {
                if (_agentExtResult_ORG == null) {
                    _agentExtResult_ORG = new GetAgentExtByAgentCodeInResult();
                }
                return _agentExtResult_ORG;
            }
            set {
                Set(() => AgentExtResult_ORG, ref _agentExtResult_ORG, value);
            }
        }

        private AgentAuthAccessModel _agentAuthAccessResult;

        public AgentAuthAccessModel AgentAuthAccessResult {
            get {
                if (_agentAuthAccessResult == null) {
                    _agentAuthAccessResult = new AgentAuthAccessModel();
                }
                return _agentAuthAccessResult;
            }
            set {
                Set(() => AgentAuthAccessResult, ref _agentAuthAccessResult, value);
            }

        }

        private AgentAuthAccessModel _agentAuthAccessResult_ORG;

        public AgentAuthAccessModel AgentAuthAccessResult_ORG {
            get {
                if (_agentAuthAccessResult_ORG == null) {
                    _agentAuthAccessResult_ORG = new AgentAuthAccessModel();
                }
                return _agentAuthAccessResult_ORG;
            }
            set {
                Set(() => AgentAuthAccessResult_ORG, ref _agentAuthAccessResult_ORG, value);
            }

        }

        private PopupAgentDtlLogModel __agentDtlLogModel;
        public PopupAgentDtlLogModel AgentDtlLogModel {
            get { return __agentDtlLogModel; }
            set {
                Set(() => AgentDtlLogModel, ref __agentDtlLogModel, value);
            }
        }


        private ObservableCollection<GetAgentRemarkHisForAgentSummayResult> _agentRemarkHisList;

        public ObservableCollection<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisList {
            get { return _agentRemarkHisList; }
            set {
                Set(() => AgentRemarkHisList, ref _agentRemarkHisList, value);
            }
        }

        private ObservableCollection<GetAgentJunketResult> _agentJunketList;

        public ObservableCollection<GetAgentJunketResult> AgentJunketList {
            get { return _agentJunketList; }
            set {
                Set(() => AgentJunketList, ref _agentJunketList, value);
            }
        }

        private ObservableCollection<GetAgentJunketSalesResult> _agentJunketSalesList;

        public ObservableCollection<GetAgentJunketSalesResult> AgentJunketSalesList {
            get { return _agentJunketSalesList; }
            set {
                Set(() => AgentJunketSalesList, ref _agentJunketSalesList, value);
            }
        }

        private ObservableCollection<CountryCodeModel> _countryList;

        public ObservableCollection<CountryCodeModel> CountryList {
            get { return _countryList; }
            set {
                Set(() => CountryList, ref _countryList, value);
            }
        }

        private ObservableCollection<UcCompanyModel> _compList;

        public ObservableCollection<UcCompanyModel> CompList {
            get { return _compList; }
            set {
                Set(() => CompList, ref _compList, value);
            }
        }

        private ObservableCollection<mLookupModel> _provinceList;

        public ObservableCollection<mLookupModel> ProvinceList {
            get { return _provinceList; }
            set {
                Set(() => ProvinceList, ref _provinceList, value);
            }
        }

        private ObservableCollection<PlaceOfIssueModel> _placeOfIssueList;

        public ObservableCollection<PlaceOfIssueModel> PlaceOfIssueList {
            get { return _placeOfIssueList; }
            set {
                Set(() => PlaceOfIssueList, ref _placeOfIssueList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentTypeList;

        public ObservableCollection<mLookupModel> AgentTypeList {
            get { return _agentTypeList; }
            set {
                Set(() => AgentTypeList, ref _agentTypeList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentLevelList;

        public ObservableCollection<mLookupModel> AgentLevelList {
            get { return _agentLevelList; }
            set {
                Set(() => AgentLevelList, ref _agentLevelList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentAcctTypeList;

        public ObservableCollection<mLookupModel> AgentAcctTypeList {
            get { return _agentAcctTypeList; }
            set {
                Set(() => AgentAcctTypeList, ref _agentAcctTypeList, value);
            }
        }

        private ObservableCollection<mLookupModel> _agentAppliedByList;

        public ObservableCollection<mLookupModel> AgentAppliedByList {
            get { return _agentAppliedByList; }
            set {
                Set(() => AgentAppliedByList, ref _agentAppliedByList, value);
            }
        }

        private ObservableCollection<mLookupModel> _spokenLangList;

        public ObservableCollection<mLookupModel> SpokenLangList {
            get { return _spokenLangList; }
            set {
                Set(() => SpokenLangList, ref _spokenLangList, value);
            }
        }

        private ObservableCollection<mLookupModel> _writtenLangList;

        public ObservableCollection<mLookupModel> WrittenLangList {
            get { return _writtenLangList; }
            set {
                Set(() => WrittenLangList, ref _writtenLangList, value);
            }
        }

        private ObservableCollection<mLookupModel> _contactMethodList;

        public ObservableCollection<mLookupModel> ContactMethodList {
            get { return _contactMethodList; }
            set {
                Set(() => ContactMethodList, ref _contactMethodList, value);
            }
        }

        private ObservableCollection<mLookupModel> _overseasFrequencyList;

        public ObservableCollection<mLookupModel> OverseasFrequencyList {
            get { return _overseasFrequencyList; }
            set {
                Set(() => OverseasFrequencyList, ref _overseasFrequencyList, value);
            }
        }

        private ObservableCollection<mLookupModel> _otherCageTypeList;

        public ObservableCollection<mLookupModel> OtherCageTypeList {
            get { return _otherCageTypeList; }
            set {
                Set(() => OtherCageTypeList, ref _otherCageTypeList, value);
            }
        }

        private ObservableCollection<mLookupModel> _overseasAreaList;

        public ObservableCollection<mLookupModel> OverseasAreaList {
            get { return _overseasAreaList; }
            set {
                Set(() => OverseasAreaList, ref _overseasAreaList, value);
            }
        }

        /*
        private ObservableCollection<mLookupModel> _isNewFormatAgentCodeLineGrpVList;
        public ObservableCollection<mLookupModel> IsNewFormatAgentCodeLineGrpVList {
            get { return _isNewFormatAgentCodeLineGrpVList; }
            set {
                Set(() => IsNewFormatAgentCodeLineGrpVList, ref _isNewFormatAgentCodeLineGrpVList, value);
            }
        }*/
        private ObservableCollection<mSysTableModel> _isNewFormatAgentCodeLineGrpVList;

        public ObservableCollection<mSysTableModel> IsNewFormatAgentCodeLineGrpVList {
            get { return _isNewFormatAgentCodeLineGrpVList; }
            set {
                Set(() => IsNewFormatAgentCodeLineGrpVList, ref _isNewFormatAgentCodeLineGrpVList, value);
            }
        }

        private ObservableCollection<GetAgentLangResult> _agentLangList;

        public ObservableCollection<GetAgentLangResult> AgentLangList {
            get { return _agentLangList; }
            set {
                Set(() => AgentLangList, ref _agentLangList, value);
            }
        }

        private ObservableCollection<GetAgentExistsResult> _agentExistsList;

        public ObservableCollection<GetAgentExistsResult> AgentExistsList {
            get { return _agentExistsList; }
            set {
                Set(() => AgentExistsList, ref _agentExistsList, value);
            }
        }

        private DataList<GetUsrSMSGroupSetResult> __UsrSMSGroupSet;

        public DataList<GetUsrSMSGroupSetResult> UsrSMSGroupSet {
            get { return __UsrSMSGroupSet; }
            set {
                Set(() => UsrSMSGroupSet, ref __UsrSMSGroupSet, value);
            }
        }

        private DataList<GetUsrSMSTel_ByUserResult> __UsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> UsrSMSTel_ByUser {
            get { return __UsrSMSTel_ByUser; }
            set {
                Set(() => UsrSMSTel_ByUser, ref __UsrSMSTel_ByUser, value);
            }
        }


        private List<SMSTelModel> __UsrSMSTel_ByUser_Display;

        public List<SMSTelModel> UsrSMSTel_ByUser_Display {
            get { return __UsrSMSTel_ByUser_Display; }
            set {
                Set(() => UsrSMSTel_ByUser_Display, ref __UsrSMSTel_ByUser_Display, value);
            }
        }


        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __UsrMTBSMSTel_ByAgentCodeIn;
        public DataList<GetUsrSMSTel_ByAgentCodeInResult> UsrMTBSMSTel_ByAgentCodeIn {
            get { return __UsrMTBSMSTel_ByAgentCodeIn; }
            set {
                Set(() => UsrMTBSMSTel_ByAgentCodeIn, ref __UsrMTBSMSTel_ByAgentCodeIn, value);
            }
        }


        private List<MTBTelInputModel> __UsrMTBSMSTel_ByAgentCodeIn_Display;
        public List<MTBTelInputModel> UsrMTBSMSTel_ByAgentCodeIn_Display {
            get { return __UsrMTBSMSTel_ByAgentCodeIn_Display; }
            set {
                Set(() => UsrMTBSMSTel_ByAgentCodeIn_Display, ref __UsrMTBSMSTel_ByAgentCodeIn_Display, value);
            }
        }





        private DataList<GetUsrSMSTel_ByUserResult> __OrgUsrSMSTel_ByUser;

        public DataList<GetUsrSMSTel_ByUserResult> OrgUsrSMSTel_ByUser {
            get { return __OrgUsrSMSTel_ByUser; }
            set {
                Set(() => OrgUsrSMSTel_ByUser, ref __OrgUsrSMSTel_ByUser, value);
            }
        }

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __UsrSMSTel_ByAgentCodeIn;

        public DataList<GetUsrSMSTel_ByAgentCodeInResult> UsrSMSTel_ByAgentCodeIn {
            get { return __UsrSMSTel_ByAgentCodeIn; }
            set {
                Set(() => UsrSMSTel_ByAgentCodeIn, ref __UsrSMSTel_ByAgentCodeIn, value);
            }
        }


        private List<UcTelInputModel> __UsrSMSTel_ByAgentCodeIn_Display;

        public List<UcTelInputModel> UsrSMSTel_ByAgentCodeIn_Display {
            get { return __UsrSMSTel_ByAgentCodeIn_Display; }
            set {
                Set(() => UsrSMSTel_ByAgentCodeIn_Display, ref __UsrSMSTel_ByAgentCodeIn_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByAgentCodeInResult> __OrgUsrSMSTel_ByAgentCodeIn;

        public DataList<GetUsrSMSTel_ByAgentCodeInResult> OrgUsrSMSTel_ByAgentCodeIn {
            get { return __OrgUsrSMSTel_ByAgentCodeIn; }
            set {
                Set(() => OrgUsrSMSTel_ByAgentCodeIn, ref __OrgUsrSMSTel_ByAgentCodeIn, value);
            }
        }

        public List<Share.Models.Option> CurrCodeSource { get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.Key)).ToList(); } }

        public List<Share.Models.Option> ChipCodeSource {
            get {
                return Share.Global.OptionLst.ChipCodeOptLst.Options.ToList();
            }
        }

        private List<Option> __agentAccountTypeLst;
        public List<Option> AgentAccountTypeLst {
            //OP#12731 - 代理,玩家及股東級別
            get { return __agentAccountTypeLst; }
            set {
                Set(() => AgentAccountTypeLst, ref __agentAccountTypeLst, value);
            }
        }


        private ObservableCollection<DepartmentModel> __specialCreateDeptLst;
        public ObservableCollection<DepartmentModel> SpecialCreateDeptLst {
            get { return __specialCreateDeptLst; }
            set {
                Set(() => SpecialCreateDeptLst, ref __specialCreateDeptLst, value);
            }
        }

        private ObservableCollection<mLookupModel> __specialCreateContentLst;
        public ObservableCollection<mLookupModel> SpecialCreateContentLst {
            get { return __specialCreateContentLst; }
            set {
                Set(() => SpecialCreateContentLst, ref __specialCreateContentLst, value);
            }
        }

        private ObservableCollection<mLookupModel> __isSpecialCreateQualifiedLst;
        public ObservableCollection<mLookupModel> IsSpecialCreateQualifiedLst {
            get { return __isSpecialCreateQualifiedLst; }
            set {
                Set(() => IsSpecialCreateQualifiedLst, ref __isSpecialCreateQualifiedLst, value);
            }
        }

        private ObservableCollection<mLookupModel> _professionList;

        public ObservableCollection<mLookupModel> ProfessionList {
            get { return _professionList; }
            set {
                Set(() => ProfessionList, ref _professionList, value);
            }
        }

        private ObservableCollection<mLookupModel> _sourceOfFundList;

        public ObservableCollection<mLookupModel> SourceOfFundList {
            get { return _sourceOfFundList; }
            set {
                Set(() => SourceOfFundList, ref _sourceOfFundList, value);
            }
        }

        private string __wAccountType_Org;

        public string wAccountType_Org {
            get { return __wAccountType_Org; }
            set {
                Set(() => wAccountType_Org, ref __wAccountType_Org, value);
            }
        }

        //OverseasTimesOthers
        private string _overseasTimesOthers = string.Empty;

        public string OverseasTimesOthers {
            get {
                return _overseasTimesOthers;
            }
            set {
                if (_overseasTimesOthers != value) {
                    Set(() => OverseasTimesOthers, ref _overseasTimesOthers, value);
                }
            }
        }

        private string _overseasTimesOthers_ORG = string.Empty;

        public string OverseasTimesOthers_ORG {
            get {
                return _overseasTimesOthers_ORG;
            }
            set {
                if (_overseasTimesOthers_ORG != value) {
                    Set(() => OverseasTimesOthers_ORG, ref _overseasTimesOthers_ORG, value);
                }
            }
        }

        private string _iouContractNoAgentCode = null;

        public string IOUContractNoAgentCode {
            get {
                return _iouContractNoAgentCode;
            }
            set {
                if (_iouContractNoAgentCode != value) {
                    _iouContractNoAgentCode = value;
                    this.RaisePropertyChanged("IOUContractNoAgentCode");
                }
            }
        }

        private string _crContractNoAgentCode = null;

        public string CrContractNoAgentCode {
            get {
                return _crContractNoAgentCode;
            }
            set {
                if (_crContractNoAgentCode != value) {
                    _crContractNoAgentCode = value;
                    this.RaisePropertyChanged("CrContractNoAgentCode");
                }
            }
        }

        private string _iouContractNoCode = null;

        public string IOUContractNoCode {
            get {
                return _iouContractNoCode;
            }
            set {
                if (_iouContractNoCode != value) {
                    _iouContractNoCode = value;
                    this.RaisePropertyChanged("IOUContractNoCode");
                }
            }
        }

        private string _crContractNoCode = null;

        public string CrContractNoCode {
            get {
                return _crContractNoCode;
            }
            set {
                if (_crContractNoCode != value) {
                    _crContractNoCode = value;
                    this.RaisePropertyChanged("CrContractNoCode");
                }
            }
        }

        private string _iouContractNoSuffix = null;

        public string IOUContractNoSuffix {
            get {
                return _iouContractNoSuffix;
            }
            set {
                if (_iouContractNoSuffix != value) {
                    _iouContractNoSuffix = value;
                    this.RaisePropertyChanged("IOUContractNoSuffix");
                }
            }
        }

        private string _crContractNoSuffix = null;

        public string CrContractNoSuffix {
            get {
                return _crContractNoSuffix;
            }
            set {
                if (_crContractNoSuffix != value) {
                    _crContractNoSuffix = value;
                    this.RaisePropertyChanged("CrContractNoSuffix");
                }
            }
        }

        private string _cashIouContractNoAgentCode = null;

        public string CashIOUContractNoAgentCode {
            get {
                return _cashIouContractNoAgentCode;
            }
            set {
                if (_cashIouContractNoAgentCode != value) {
                    _cashIouContractNoAgentCode = value;
                    this.RaisePropertyChanged("CashIOUContractNoAgentCode");
                }
            }
        }

        private string _cashIouContractNoCode = null;

        public string CashIOUContractNoCode {
            get {
                return _cashIouContractNoCode;
            }
            set {
                if (_cashIouContractNoCode != value) {
                    _cashIouContractNoCode = value;
                    this.RaisePropertyChanged("CashIOUContractNoCode");
                }
            }
        }

        private string _cashIouContractNoSuffix = null;

        public string CashIOUContractNoSuffix {
            get {
                return _cashIouContractNoSuffix;
            }
            set {
                if (_cashIouContractNoSuffix != value) {
                    _cashIouContractNoSuffix = value;
                    this.RaisePropertyChanged("CashIOUContractNoSuffix");
                }
            }
        }

        private bool _iouContractNoSuffixIsEnabled = false;

        public bool IOUContractNoSuffix_IsEnabled {
            get {
                return _iouContractNoSuffixIsEnabled;
            }
            set {
                if (_iouContractNoSuffixIsEnabled != value) {
                    _iouContractNoSuffixIsEnabled = value;
                    this.RaisePropertyChanged("IOUContractNoSuffix_IsEnabled");
                }
            }
        }

        private bool _crContractNoSuffixIsEnabled = false;

        public bool CrContractNoSuffix_IsEnabled {
            get {
                return _crContractNoSuffixIsEnabled;
            }
            set {
                if (_crContractNoSuffixIsEnabled != value) {
                    _crContractNoSuffixIsEnabled = value;
                    this.RaisePropertyChanged("CrContractNoSuffix_IsEnabled");
                }
            }
        }

        private bool _cashIouContractNoSuffixIsEnabled = false;

        public bool CashIOUContractNoSuffix_IsEnabled {
            get {
                return _cashIouContractNoSuffixIsEnabled;
            }
            set {
                if (_cashIouContractNoSuffixIsEnabled != value) {
                    _cashIouContractNoSuffixIsEnabled = value;
                    this.RaisePropertyChanged("CashIOUContractNoSuffix_IsEnabled");
                }
            }
        }




        private bool _iouContractNoCodeIsEnabled = false;

        public bool IOUContractNoCode_IsEnabled {
            get {
                return _iouContractNoCodeIsEnabled;
            }
            set {
                if (_iouContractNoCodeIsEnabled != value) {
                    _iouContractNoCodeIsEnabled = value;
                    this.RaisePropertyChanged("IOUContractNoCode_IsEnabled");
                }
            }
        }

        private bool _crContractNoCodeIsEnabled = false;

        public bool CrContractNoCode_IsEnabled {
            get {
                return _crContractNoCodeIsEnabled;
            }
            set {
                if (_crContractNoCodeIsEnabled != value) {
                    _crContractNoCodeIsEnabled = value;
                    this.RaisePropertyChanged("CrContractNoCode_IsEnabled");
                }
            }
        }

        private bool _btnEditIOUContractNo_IsEnabled = false;

        public bool btnEditIOUContractNo_IsEnabled {
            get {
                return _btnEditIOUContractNo_IsEnabled;
            }
            set {
                if (_btnEditIOUContractNo_IsEnabled != value) {
                    _btnEditIOUContractNo_IsEnabled = value;
                    this.RaisePropertyChanged("btnEditIOUContractNo_IsEnabled");
                }
            }
        }

        private bool _btnEditCrContractNo_IsEnabled = false;

        public bool btnEditCrContractNo_IsEnabled {
            get {
                return _btnEditCrContractNo_IsEnabled;
            }
            set {
                if (_btnEditCrContractNo_IsEnabled != value) {
                    _btnEditCrContractNo_IsEnabled = value;
                    this.RaisePropertyChanged("btnEditCrContractNo_IsEnabled");
                }
            }
        }

        private string _countryCodeWTelSms = null;

        public string CountryCode_wTelSMS {
            get {
                return _countryCodeWTelSms;
            }
            set {
                if (_countryCodeWTelSms != value) {
                    _countryCodeWTelSms = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS = (_countryCodeWTelSms ?? "") + (AgentDtlResult.wTelSMS ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS");
                }
            }
        }

        private string _countryCodeWTelSmsIou = null;

        public string CountryCode_wTelSMS_IOU {
            get {
                return _countryCodeWTelSmsIou;
            }
            set {
                if (_countryCodeWTelSmsIou != value) {
                    _countryCodeWTelSmsIou = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS_IOU = (_countryCodeWTelSmsIou ?? "") + (AgentDtlResult.wTelSMS_IOU ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS_IOU");
                }
            }
        }

        private string _countryCodeWTelSmsRoll = null;

        public string CountryCode_wTelSMS_Roll {
            get {
                return _countryCodeWTelSmsRoll;
            }
            set {
                if (_countryCodeWTelSmsRoll != value) {
                    _countryCodeWTelSmsRoll = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS_Roll = (_countryCodeWTelSmsRoll ?? "") + (AgentDtlResult.wTelSMS_Roll ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS_Roll");
                }
            }
        }

        private string _countryCodeWTelSmsExp = null;

        public string CountryCode_wTelSMS_Exp {
            get {
                return _countryCodeWTelSmsExp;
            }
            set {
                if (_countryCodeWTelSmsExp != value) {
                    _countryCodeWTelSmsExp = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS_Exp = (_countryCodeWTelSmsExp ?? "") + (AgentDtlResult.wTelSMS_Exp ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS_Exp");
                }
            }
        }

        private string _countryCodeWTelSmsOpIntroducer = null;

        public string CountryCode_wTelSMS_OpIntroducer {
            get {
                return _countryCodeWTelSmsOpIntroducer;
            }
            set {
                if (_countryCodeWTelSmsOpIntroducer != value) {
                    _countryCodeWTelSmsOpIntroducer = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS_OpIntroducer = (_countryCodeWTelSmsOpIntroducer ?? "") + (AgentDtlResult.wTelSMS_OpIntroducer ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS_OpIntroducer");
                }
            }
        }

        private string _countryCodeWTelSmsForeign = null;

        public string CountryCode_wTelSMS_Foreign {
            get {
                return _countryCodeWTelSmsForeign;
            }
            set {
                if (_countryCodeWTelSmsForeign != value) {
                    _countryCodeWTelSmsForeign = value;
                    if (AgentDtlResult != null) {
                        AgentDtlResult.wTelSMS_Foreign = (_countryCodeWTelSmsForeign ?? "") + (AgentDtlResult.wTelSMS_Foreign ?? "");
                    }
                    this.RaisePropertyChanged("CountryCode_wTelSMS_Foreign");
                }
            }
        }

        private GetAgent_ByKeyResult _upLvAgent = new GetAgent_ByKeyResult();

        public GetAgent_ByKeyResult UpLvAgent {
            get {
                return _upLvAgent;
            }
            set {
                Set(() => UpLvAgent, ref _upLvAgent, value);
                RaisePropertyChanged("UpLvAgent");
                RaisePropertyChanged("UpLvAgentCName");
            }
        }

        public string UpLvAgentCName {
            get {
                if (UpLvAgent != null && UpLvAgent.RowID > 0) {
                    return UpLvAgent.wAgentCode + " (" + UpLvAgent.wCName + ")";
                } else {
                    return " -- ";
                }
            }
        }

        private bool _isProvEnable;

        public bool IsProvEnable {
            get { return _isProvEnable; }
            set {
                Set(() => IsProvEnable, ref _isProvEnable, value);
            }
        }

        public string btnGenWebPWContent {
            get { return AgentDtlResult == null ? Lang.btnSetPassword : string.IsNullOrEmpty(AgentDtlResult.wWebPassword) ? Lang.btnSetPassword : Lang.txtResetPwd; }
            //set {
            //    Set(() => btnGenWebPWContent, ref _btnGenWebPWContent, value);
            //}
        }

        private string _FollowByUsrCName = "";

        public string FollowByUsrCName {
            get { return _FollowByUsrCName; }
            set {
                Set(() => FollowByUsrCName, ref _FollowByUsrCName, value);
            }
        }

        public bool VisRemarkHis {
            get { return PageActionType != ActionType.INSERT; }
        }

        public bool IsShowAgentSpecial {
            get {
                return Check_RoleFunction("VIEW", "AGENTSPECIAL");
            }
        }

        public bool IsShowAgentSpecialAccountType {
            get {
                return Check_RoleFunction("VIEW", "AGENTSPECIALACCTYPE");
            }
        }

        private string _AgentRelateDisplay = "XXXXX";

        public string AgentRelateDisplay {
            get { return _AgentRelateDisplay; }
            set {
                Set(() => AgentRelateDisplay, ref _AgentRelateDisplay, value);
            }
        }

        private string _adminAction;

        public string AdminAction {
            get { return _adminAction; }
            set {
                Set(() => AdminAction, ref _adminAction, value);
            }
        }



        public bool IsSendSMS {
            get { return _sendSMS; }
            set {
                Set(() => IsSendSMS, ref _sendSMS, value);
            }
        }

        private bool _isShareAgent = false;
        public bool IsShareAgent {
            get { return _isShareAgent; }
            set {
                Set(() => IsShareAgent, ref _isShareAgent, value);
            }
        }

        public bool IsEnableAccountType {
            //OP#12731 - 代理,玩家及股東級別            
            //get { return LoginInfo.RoleFunctionList.Any(r => r.wActionType == "ACCTYPE" && r.wFunctionCd == "AGENTDTL"); }
            get { return true; }
        }

        private bool _isEnabledIsSpecialCreateQualified = false;
        public bool IsEnabledIsSpecialCreateQualified {
            get { return _isEnabledIsSpecialCreateQualified; }
            set {
                Set(() => IsEnabledIsSpecialCreateQualified, ref _isEnabledIsSpecialCreateQualified, value);
            }
        }

        private bool _isShowTel = false;
        public bool IsShowTel {
            get { return _isShowTel; }
            set {
                Set(() => IsShowTel, ref _isShowTel, value);
            }
        }

        private bool _isShowMTBTel = false;
        public bool IsShowMTBTel {
            get { return _isShowMTBTel; }
            set {
                Set(() => IsShowMTBTel, ref _isShowMTBTel, value);
            }
        }

        private Visibility _visEditMTBSMS = Visibility.Collapsed;
        public Visibility VisEditMTBSMS {
            get { return _visEditMTBSMS; }
            set {
                Set(() => VisEditMTBSMS, ref _visEditMTBSMS, value);
            }
        }



        private Visibility _visIsSpecialCreateQualified = Visibility.Collapsed;
        public Visibility VisIsSpecialCreateQualified {
            get { return _visIsSpecialCreateQualified; }
            set {
                Set(() => VisIsSpecialCreateQualified, ref _visIsSpecialCreateQualified, value);
            }
        }

        private Visibility _visSpecialCreateAcct = Visibility.Collapsed;
        public Visibility VisSpecialCreateAcct {
            get { return _visSpecialCreateAcct; }
            set {
                Set(() => VisSpecialCreateAcct, ref _visSpecialCreateAcct, value);
            }
        }

        private ObservableCollection<SunAppAuthRightItem> _SunAppAuthRight = new ObservableCollection<SunAppAuthRightItem>();
        public ObservableCollection<SunAppAuthRightItem> SunAppAuthRight {
            get { return _SunAppAuthRight; }
            set {
                Set(() => SunAppAuthRight, ref _SunAppAuthRight, value);
                this.RaisePropertyChanged("SunAppAuthRight");

            }
        }
        public byte[] wBytePhoto {
            get { return _wBytePhoto; }
            set {
                Set(() => wBytePhoto, ref _wBytePhoto, value);
            }
        }

        private string _wRelateAgentCodeDisplay;
        public string wRelateAgentCodeDisplay {
            get { return _wRelateAgentCodeDisplay; }
            set {
                Set(() => wRelateAgentCodeDisplay, ref _wRelateAgentCodeDisplay, value);
            }
        }

        private string _wRelateAgentCodeDisplay_ORG;
        public string wRelateAgentCodeDisplay_ORG {
            get { return _wRelateAgentCodeDisplay_ORG; }
            set {
                Set(() => wRelateAgentCodeDisplay_ORG, ref _wRelateAgentCodeDisplay_ORG, value);
            }
        }

        private string _wIntroducerCodeDisplay;
        public string wIntroducerCodeDisplay {
            get { return _wIntroducerCodeDisplay; }
            set {
                Set(() => wIntroducerCodeDisplay, ref _wIntroducerCodeDisplay, value);
            }
        }

        private string _wIntroducerCodeDisplay_ORG;
        public string wIntroducerCodeDisplay_ORG {
            get { return _wIntroducerCodeDisplay_ORG; }
            set {
                Set(() => wIntroducerCodeDisplay_ORG, ref _wIntroducerCodeDisplay_ORG, value);
            }
        }

        private string _wIntroducerCodeDisplay2;
        public string wIntroducerCodeDisplay2 {
            get { return _wIntroducerCodeDisplay2; }
            set {
                Set(() => wIntroducerCodeDisplay2, ref _wIntroducerCodeDisplay2, value);
            }
        }

        private string _wIntroducerCodeDisplay2_ORG;
        public string wIntroducerCodeDisplay2_ORG {
            get { return _wIntroducerCodeDisplay2_ORG; }
            set {
                Set(() => wIntroducerCodeDisplay2_ORG, ref _wIntroducerCodeDisplay2_ORG, value);
            }
        }

        private string _wReferrerNoDisplay;
        public string wReferrerNoDisplay {
            get { return _wReferrerNoDisplay; }
            set {
                Set(() => wReferrerNoDisplay, ref _wReferrerNoDisplay, value);
            }
        }

        private string _wReferrerNoDisplay_ORG;
        public string wReferrerNoDisplay_ORG {
            get { return _wReferrerNoDisplay_ORG; }
            set {
                Set(() => wReferrerNoDisplay_ORG, ref _wReferrerNoDisplay_ORG, value);
            }
        }


        #region ICommand






        private RelayCommand _deleteCommand = null;

        public RelayCommand DeleteCommand {
            get {
                if (_deleteCommand == null) {
                    _deleteCommand = new RelayCommand(
                       () => this.OnDeleteCommand(),
                      () => __btnDelete_IsEnabled);
                }
                return _deleteCommand;
            }
        }

        private RelayCommand<TextBox> _similarAgentExistsCommand = null;

        public RelayCommand<TextBox> SimilarAgentExistsCommand {
            get {
                if (_similarAgentExistsCommand == null) {
                    _similarAgentExistsCommand = new RelayCommand<TextBox>(
                       (tb) => this.OnSimilarAgentExistsCommand(tb),
                      (tb) => tb != null && !String.IsNullOrWhiteSpace(tb.Text));
                }
                return _similarAgentExistsCommand;
            }
        }

        private RelayCommand<string> _smsSameAboveCommand = null;

        public RelayCommand<string> SMSSameAboveCommand {
            get {
                if (_smsSameAboveCommand == null) {
                    _smsSameAboveCommand = new RelayCommand<string>(
                       (value) => this.OnSMSSameAboveCommand(value),
                      (value) => value != null);
                }
                return _smsSameAboveCommand;
            }
        }

        private RelayCommand<TextBox> _contractNoLostFocusCommand = null;

        public RelayCommand<TextBox> ContractNo_LostFocusCommand {
            get {
                if (_contractNoLostFocusCommand == null) {
                    _contractNoLostFocusCommand = new RelayCommand<TextBox>(
                       (tb) => this.OnContractNo_LostFocusCommand(tb),
                      (tb) => tb != null && !String.IsNullOrWhiteSpace(tb.Text));
                }
                return _contractNoLostFocusCommand;
            }
        }

        public RelayCommand _EditIOUContractNoCommand = null;

        public RelayCommand EditIOUContractNoCommand {
            get {
                if (_EditIOUContractNoCommand == null) {
                    _EditIOUContractNoCommand = new RelayCommand(
                       () => this.OnEditIOUContractNoCommand(),
                      () => true);
                }
                return _EditIOUContractNoCommand;
            }
        }

        public RelayCommand _EditCrContractNoCommand = null;

        public RelayCommand EditCrContractNoCommand {
            get {
                if (_EditCrContractNoCommand == null) {
                    _EditCrContractNoCommand = new RelayCommand(
                       () => this.OnEditCrContractNoCommand(),
                      () => true);
                }
                return _EditCrContractNoCommand;
            }
        }

        private RelayCommand<TextBox> _SameAboveCommand = null;

        public RelayCommand<TextBox> SameAboveCommand {
            get {
                if (_SameAboveCommand == null) {
                    _SameAboveCommand = new RelayCommand<TextBox>(
                       (tb) => this.OnSameAboveCommand(tb),
                      (tb) => tb != null);
                }
                return _SameAboveCommand;
            }
        }

        private RelayCommand<TextBox> _SetEmptyStringCommand = null;

        public RelayCommand<TextBox> SetEmptyStringCommand {
            get {
                if (_SetEmptyStringCommand == null) {
                    _SetEmptyStringCommand = new RelayCommand<TextBox>(
                       (tb) => this.OnSetEmptyStringCommand(tb),
                      (tb) => tb != null);
                }
                return _SetEmptyStringCommand;
            }
        }

        public RelayCommand<CountryCodeModel> _country_SelectionChangedCommand;

        public RelayCommand<CountryCodeModel> Country_SelectionChangedCommand {
            get {
                if (_country_SelectionChangedCommand == null) {
                    _country_SelectionChangedCommand = new RelayCommand<CountryCodeModel>(
                       (g) => OnCountry_SelectionChangedCommand(g));
                }
                return _country_SelectionChangedCommand;
            }
        }

        private RelayCommand<string> _AddDayCommand = null;

        public RelayCommand<string> AddDayCommand {
            get {
                if (_AddDayCommand == null) {
                    _AddDayCommand = new RelayCommand<string>(
                       (days) => this.OnAddDayCommand(days),
                      (days) => true);
                }
                return _AddDayCommand;
            }
        }


        private RelayCommand _GenWebPasswordCommand = null;

        public RelayCommand GenWebPasswordCommand {
            get {
                if (_GenWebPasswordCommand == null) {
                    _GenWebPasswordCommand = new RelayCommand(
                       () => this.OnGenWebPasswordCommand(),
                      () => true);
                }
                return _GenWebPasswordCommand;
            }
        }

        private RelayCommand<string> _AddMonthCommand = null;

        public RelayCommand<string> AddMonthCommand {
            get {
                if (_AddMonthCommand == null) {
                    _AddMonthCommand = new RelayCommand<string>(
                       (m) => this.OnAddMonthCommand(m),
                      (m) => true);
                }
                return _AddMonthCommand;
            }
        }

        private RelayCommand _DateNeverCommand = null;

        public RelayCommand DateNeverCommand {
            get {
                if (_DateNeverCommand == null) {
                    _DateNeverCommand = new RelayCommand(
                       () => this.OnDateNeverCommand(),
                      () => true);
                }
                return _DateNeverCommand;
            }
        }

        public RelayCommand _AddNewAgentRemarkHisCommand = null;

        public RelayCommand AddNewAgentRemarkHisCommand {
            get {
                if (_AddNewAgentRemarkHisCommand == null) {
                    _AddNewAgentRemarkHisCommand = new RelayCommand(
                       () => this.OnAddNewAgentRemarkHisCommand(),
                      () => true);
                }
                return _AddNewAgentRemarkHisCommand;
            }
        }

        public RelayCommand<GetAgentRemarkHisForAgentSummayResult> _EditAgentRemarkHisCommand = null;

        public RelayCommand<GetAgentRemarkHisForAgentSummayResult> EditAgentRemarkHisCommand {
            get {
                if (_EditAgentRemarkHisCommand == null) {
                    _EditAgentRemarkHisCommand = new RelayCommand<GetAgentRemarkHisForAgentSummayResult>(
                       (g) => this.OnEditAgentRemarkHisCommand(g));
                }
                return _EditAgentRemarkHisCommand;
            }
        }

        public RelayCommand _popUpAgentManagerCommand = null;

        public RelayCommand PopUpAgentManagerCommand {
            get {
                if (_popUpAgentManagerCommand == null) {
                    _popUpAgentManagerCommand = new RelayCommand(
                       () => this.OnPopUpAgentManagerCommand());
                }
                return _popUpAgentManagerCommand;
            }
        }

        public RelayCommand _agentType_Agent_SelectionChangedCommand = null;

        public RelayCommand AgentType_Agent_SelectionChangedCommand {
            get {
                if (_agentType_Agent_SelectionChangedCommand == null) {
                    _agentType_Agent_SelectionChangedCommand = new RelayCommand(
                       () => this.OnAgentType_Agent_SelectionChangedCommand());
                }
                return _agentType_Agent_SelectionChangedCommand;
            }
        }

        private ICommand _newAuthorizeCommand;

        public ICommand NewAuthorizeCommand {
            get {
                if (_newAuthorizeCommand == null) {
                    _newAuthorizeCommand = new RelayCommand(() => OnNewAuthorizeCommand());
                }
                return _newAuthorizeCommand;
            }
        }

        public ICommand __addTelCommand;

        public ICommand AddTelCommand {
            get {
                if (__addTelCommand == null) {
                    __addTelCommand = new RelayCommand(() => this.OnAddTelCommand(), () => true);
                }

                return __addTelCommand;
            }
        }

        public ICommand __showTelCommand;

        public ICommand ShowTelCommand {
            get {
                if (__showTelCommand == null) {
                    __showTelCommand = new RelayCommand(() => this.OnShowTelCommand(), () => true);
                }

                return __showTelCommand;
            }
        }

        public ICommand __showMTBTelCommand;

        public ICommand ShowMTBTelCommand {
            get {
                if (__showMTBTelCommand == null) {
                    __showMTBTelCommand = new RelayCommand(() => this.OnShowMTBTelCommand(), () => true);
                }

                return __showMTBTelCommand;
            }
        }

        public RelayCommand _AddSMSTel = null;

        public RelayCommand AddSMSTel {
            get {
                if (_AddSMSTel == null) {
                    _AddSMSTel = new RelayCommand(
                       () => this.OnAddSMSTelCommand(),
                      () => true);
                }
                return _AddSMSTel;
            }
        }

        public RelayCommand _AddMTBSMSTel = null;

        public RelayCommand AddMTBSMSTel {
            get {
                if (_AddMTBSMSTel == null) {
                    _AddMTBSMSTel = new RelayCommand(
                       () => this.OnAddMTBSMSTelCommand(),
                      () => true);
                }
                return _AddMTBSMSTel;
            }
        }

        public RelayCommand _AddNewAgentJunketCommand = null;

        public RelayCommand AddNewAgentJunketCommand {
            get {
                if (_AddNewAgentJunketCommand == null) {
                    _AddNewAgentJunketCommand = new RelayCommand(
                       () => this.OnAddNewAgentJunketCommand(),
                      () => true);
                }
                return _AddNewAgentJunketCommand;
            }
        }

        public RelayCommand<GetAgentJunketResult> _EditAgentJunketCommand = null;

        public RelayCommand<GetAgentJunketResult> EditAgentJunketCommand {
            get {
                if (_EditAgentJunketCommand == null) {
                    _EditAgentJunketCommand = new RelayCommand<GetAgentJunketResult>(
                       (g) => this.OnEditAgentJunketCommand(g));
                }
                return _EditAgentJunketCommand;
            }
        }

        public RelayCommand _AddNewAgentJunketSalesCommand = null;

        public RelayCommand AddNewAgentJunketSalesCommand {
            get {
                if (_AddNewAgentJunketSalesCommand == null) {
                    _AddNewAgentJunketSalesCommand = new RelayCommand(
                       () => this.OnAddNewAgentJunketSalesCommand(),
                      () => true);
                }
                return _AddNewAgentJunketSalesCommand;
            }
        }

        public RelayCommand _AccAppFormCommand = null;

        public RelayCommand AccAppFormCommand {
            get {
                if (_AccAppFormCommand == null) {
                    _AccAppFormCommand = new RelayCommand(
                       () => this.OnAccAppFormCommand(),
                      () => true);
                }
                return _AccAppFormCommand;
            }
        }

        public RelayCommand _AccQueFormCommand = null;

        public RelayCommand AccQueFormCommand {
            get {
                if (_AccQueFormCommand == null) {
                    _AccQueFormCommand = new RelayCommand(
                       () => this.OnAccQueFormCommand(),
                      () => true);
                }
                return _AccQueFormCommand;
            }
        }


        public RelayCommand<GetAgentJunketSalesResult> _EditAgentJunketSalesCommand = null;

        public RelayCommand<GetAgentJunketSalesResult> EditAgentJunketSalesCommand {
            get {
                if (_EditAgentJunketSalesCommand == null) {
                    _EditAgentJunketSalesCommand = new RelayCommand<GetAgentJunketSalesResult>(
                       (g) => this.OnEditAgentJunketSalesCommand(g));
                }
                return _EditAgentJunketSalesCommand;
            }
        }

        public RelayCommand __ChangeIVRPwdCommand = null;
        public RelayCommand __ResetIVRPwdAuthCommand = null;
        public RelayCommand __CreateBTMCardCommand = null;
        public RelayCommand __AddEditAgentExtMembershipCommand = null;
        public RelayCommand<object> __ChangeAddressCommand = null;
        public RelayCommand __AddEditAgentSMSMessageSetCommand = null;
        public RelayCommand __AddEditAgentSMSMessageSetWithTelCommand = null;

        public RelayCommand ChangeIVRPwdCommand {
            get {
                if (__ChangeIVRPwdCommand == null) {
                    __ChangeIVRPwdCommand = new RelayCommand(() => this.OnChangeIVRPwdCommand());
                }
                return __ChangeIVRPwdCommand;
            }
        }

        public RelayCommand ResetIVRPwdAuthCommand {
            get {
                if (__ResetIVRPwdAuthCommand == null) {
                    __ResetIVRPwdAuthCommand = new RelayCommand(() => this.OnResetIVRPwdAuthCommand());
                }
                return __ResetIVRPwdAuthCommand;
            }
        }

        public RelayCommand CreateBTMCardCommand {
            get {
                if (__CreateBTMCardCommand == null) {
                    __CreateBTMCardCommand = new RelayCommand(() => this.OnCreateBTMCardCommand());
                }
                return __CreateBTMCardCommand;
            }
        }

        public RelayCommand AddEditAgentExtMembershipCommand {
            get {
                if (__AddEditAgentExtMembershipCommand == null) {
                    __AddEditAgentExtMembershipCommand = new RelayCommand(() => this.OnAddEditAgentExtMembershipCommand());
                }
                return __AddEditAgentExtMembershipCommand;
            }
        }
        public RelayCommand<object> ChangeAddressCommand {
            get {
                if (__ChangeAddressCommand == null) {
                    __ChangeAddressCommand = new RelayCommand<object>((param) => this.OnChangeAddressCommand(param as string));
                }
                return __ChangeAddressCommand;
            }
        }

        private RelayCommand<object> __PopAgentSummaryCommand;
        public RelayCommand<object> PopAgentSummaryCommand {
            get {
                if (__PopAgentSummaryCommand == null) {

                    __PopAgentSummaryCommand = new RelayCommand<object>((param) => this.CreatePopup_AgentSummary(param as string));
                }
                return __PopAgentSummaryCommand;
            }
        }

        private RelayCommand _UploadRelatedContractCommand = null;
        public RelayCommand UploadRelatedContractCommand {
            get {
                if (_UploadRelatedContractCommand == null) {
                    _UploadRelatedContractCommand = new RelayCommand(() => this.CreatePopup_AgentContract());
                }
                return _UploadRelatedContractCommand;
            }
        }






        private ICommand _adminActionCommand;
        public ICommand AdminActionCommand {
            get {
                if (_adminActionCommand == null)
                    _adminActionCommand = new RelayCommand(CheckAdminAction);
                return _adminActionCommand;
            }
        }

        private RelayCommand<object> __checkEnCommand;
        public RelayCommand<object> CheckEnCommand {
            get { return __checkEnCommand ?? (__checkEnCommand = new RelayCommand<object>(OnCheckEnData)); }
        }

        public RelayCommand AddEditAgentSMSMessageSetCommand {
            get {
                if (__AddEditAgentSMSMessageSetCommand == null) {
                    __AddEditAgentSMSMessageSetCommand = new RelayCommand(() => this.OnAddEditAgentSMSMessageSetCommand());
                }
                return __AddEditAgentSMSMessageSetCommand;
            }
        }

        public RelayCommand AddEditAgentSMSMessageWithTelSetCommand {
            get {
                if (__AddEditAgentSMSMessageSetWithTelCommand == null) {
                    __AddEditAgentSMSMessageSetWithTelCommand = new RelayCommand(() => this.OnAddEditAgentSMSMessageWithTelSetCommand());
                }
                return __AddEditAgentSMSMessageSetWithTelCommand;
            }
        }


        private RelayCommand<object> _MTBTelDelCommand = null;
        public RelayCommand<object> MTBTelDelCommand {
            get {
                if (_MTBTelDelCommand == null) {
                    _MTBTelDelCommand = new RelayCommand<object>((param) => this.OnDelMTBTelCommand(param));
                }
                return _MTBTelDelCommand;
            }
        }

        #endregion ICommand

        #region Function

        public override void Run_SMSCommand() {
            SendWelcomeSMS();

            SendSMSToUpLvAgent();

            SendSMSToLvl4To9();

            BaseSetSMS(smsModelList);
        }

        public override void Run_AddCommand() {
            var _data = AgentDtlResult;
            ParamIn = new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'I',
                bActionType = ActionType.INSERT,
                Key = "NewUnderAgent",
                Agent = new GetAgent_ByKeyResult() {
                    RowID = _data.RowID,
                    wAgentCode = _data.wAgentCode,
                    wGroupNo = _data.wGroupNo,
                    wAgentCodeIn = _data.wAgentCodeIn,
                    wCName = _data.wCName,
                    wAgentLevel = _data.wAgentLevel,
                    wIsShareGrp = _data.wIsShareGrp,
                    wShareLevel = _data.wShareLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            };

            this.Preload();
            ClearData();
            base.Run_AddCommand();
        }

        private void SendWelcomeSMS() {
            if ((AgentDtlResult != null && !String.IsNullOrWhiteSpace(AgentDtlResult.wAgentCodeIn)) && IsSendSMS == true) {
                if (smsModelList == null)
                    smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_WELCOME;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
            }
        }

        private void SendAgentFollowUpdSMS(SMSAgentFollowUpdModel _model) {
            Task.Run(async () => {
                await Task.Delay(1);
                if (smsModelList == null)
                    smsModelList = new List<SetSMSModel>();

                SetSMSModel _smsModel = new SetSMSModel();
                _smsModel.wAgentCodeIn = _model.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                _smsModel.pSMSAgentFollowUpdModel = _model;
                smsModelList.Add(_smsModel);
            });

        }

        private async void SendIntroduceFollowStaffSMS(string pAgentCodeIn) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_INTRODUCE_FOLLOWSTAFF", "") == "Y") {
                GetSMSIntroduceFollowStaffTemplateTypeRp _rp = await _repository.GetSMSIntroduceFollowStaffTemplateType(new GetSMSIntroduceFollowStaffTemplateTypeRt() {
                    pAgentCodeIn = pAgentCodeIn
                });
                if (_rp.msg == "OK") {
                    GetSMSIntroduceFollowStaffTemplateTypeResult _result = new GetSMSIntroduceFollowStaffTemplateTypeResult();
                    if (_rp.wLst.Count() > 0) {
                        _result = _rp.wLst.FirstOrDefault();
                    }

                    if (_result.wIsNeedSend == "Y") {
                        if (smsModelList == null)
                            smsModelList = new List<SetSMSModel>();

                        SetSMSModel _smsModel = new SetSMSModel();
                        _smsModel.wAgentCodeIn = pAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                        _smsModel.pResult = _result.wTemplateType;
                        smsModelList.Add(_smsModel);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                }
            }
        }

        private void SendSMSToUpLvAgent() {
            if ((AgentDtlResult != null && !String.IsNullOrWhiteSpace(AgentDtlResult.wAgentCodeIn)) && IsSendSMS == true) {
                if (smsModelList == null)
                    smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_WELCOME_UPAGENT_NOTICE;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
            }
        }

        private async void SendSMSToLvl4To9() {//2018-03-14 R#45510，OP#16177,新開戶及新會籍SMS,新開戶代理及股東下線（4-9層）,注意：上線需要有VIP同事跟進才發
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_WELCOME_LVL4TO9", "") == "Y") {
                if ((AgentDtlResult != null && !String.IsNullOrWhiteSpace(AgentDtlResult.wAgentCodeIn) && AgentDtlResult.wAgentLevel >= 4 && AgentDtlResult.wAgentLevel <= 9) && IsSendSMS == true) {
                    GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp _rp = await _repository.GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(new GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt() {
                        pAgentCodeIn = AgentDtlResult.wAgentCodeIn
                    });
                    if (_rp.msg == "OK") {
                        if (_rp.wLst.Count() > 0) {
                            if (smsModelList == null)
                                smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                            _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                            _smsModel.SMSType = SMSTemplateType.SMS_WELCOME_LVL4TO9;
                            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                            _smsModel.ActionType = 'I';
                            _smsModel.pUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                            smsModelList.Add(_smsModel);
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            }
        }

        private async void SendSpecialCreateSMS() {//2018-07-23 OP#20576 會計開戶條件，特批開戶
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                if (AgentDtlResult != null && !String.IsNullOrWhiteSpace(AgentDtlResult.wAgentCodeIn) && AgentExtResult.wIsSpecialCreateAcct == "Y" && UpLvAgent.wLineGrp != "V" && IsSendSMS == true) {
                    SetBaseRp _rp = await _repository.GenAgentSpecialCreateSMS(new GenAgentSpecialCreateSMSRt() {
                        pAgentCodeIn = AgentDtlResult.wAgentCodeIn
                    });
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            }
        }

        private void OnNewAuthorizeCommand() {
            var _data = AgentDtlResult;
            ParamIn = new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'I',
                bActionType = ActionType.INSERT,
                Key = "NewAuthorize",
                Agent = new GetAgent_ByKeyResult() {
                    RowID = _data.RowID,
                    wAgentCode = _data.wAgentCode,
                    wGroupNo = _data.wGroupNo,
                    wAgentNo = _data.wAgentNo,
                    wAgentCode_Src = _data.wAgentCode_Src,
                    wAgentCode_Old = _data.wAgentCode_Old,
                    wAgentCode_Display = _data.wAgentCode_Display,
                    wAgentCodeIn = _data.wAgentCodeIn,
                    wCName = _data.wCName,
                    wAgentLevel = _data.wAgentLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            };

            ClearData();
            this.Preload();
        }

        private void OnPopUpAgentManagerCommand() {
            try {
                if (AgentDtlResult != null) {
                    Check_ActionCodeProcess("EDIT", new EditAgentManagerMessage() { bData = AgentDtlResult, bActionType = ActionType.EDIT });
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentRemarkHisCommand() {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("INSERT", new Base.Model.EditAgentRemarkHisMessage() { RowId = -1, pActionType = 'I', bActionType = ActionType.INSERT, AgentCodeIn = AgentDtlResult.wAgentCodeIn });
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnEditAgentRemarkHisCommand(GetAgentRemarkHisForAgentSummayResult record) {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("EDIT", new Base.Model.EditAgentRemarkHisMessage() { RowId = record.RowID, pActionType = 'U', bActionType = ActionType.EDIT, AgentCodeIn = AgentDtlResult.wAgentCodeIn });
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentJunketCommand() {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bAgentCodeIn = AgentDtlResult.wAgentCodeIn }, ViewModelCode.AGENTJUNKETLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnEditAgentJunketCommand(GetAgentJunketResult record) {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = record.RowID, bActionType = ActionType.EDIT, bAgentCodeIn = AgentDtlResult.wAgentCodeIn }, ViewModelCode.AGENTJUNKETLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentJunketSalesCommand() {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bAgentCodeIn = AgentDtlResult.wAgentCodeIn }, ViewModelCode.AGENTJUNKETSALESLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAccAppFormCommand() {
            Check_ActionCodeProcess("VIEW", new ModelBase(), ViewModelCode.APPLICATIONFORM);
        }

        private void OnAccQueFormCommand() {
            string strExtend = "";

            if (AgentDtlResult != null) {
                strExtend = string.Format("pReport={0}&pAgentCodeIn={1}", "RACCQUEFORM", AgentDtlResult.wAgentCodeIn);
            }

            Call_ActiveReport(strExtend, base.FunctionCd, Lang.txtQuestionnaireForm);
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, string pReportName = "", int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, pReportName, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, pReportName, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }

        private void OnEditAgentJunketSalesCommand(GetAgentJunketSalesResult record) {
            try {
                if (AgentDtlResult != null && ((!string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) || AgentDtlResult.wAgentCodeIn != ".")) {
                    Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = record.RowID, bActionType = ActionType.EDIT, bAgentCodeIn = AgentDtlResult.wAgentCodeIn }, ViewModelCode.AGENTJUNKETSALESLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnCountry_SelectionChangedCommand(CountryCodeModel g) {
            IsProvEnable = g == null || g.wCountryCode == "CHN";
            if (!IsProvEnable) {
                AgentDtlResult.wProvince = "";
            }
        }

        private void OnDateNeverCommand() {
            AgentDtlResult.wExpireDatetime = null;
        }

        private void OnAddMonthCommand(string months) {
            AgentDtlResult.wExpireDatetime = (AgentDtlResult.wExpireDatetime ?? DateTime.UtcNow.AddHours(8)).AddMonths(Convert.ToInt32(months));
        }

        private void OnAddDayCommand(string days) {
            if (days == "-1") {
                AgentDtlResult.wExpireDatetime = DateTime.UtcNow.AddHours(8).AddDays(-1);
            } else {
                AgentDtlResult.wExpireDatetime = (AgentDtlResult.wExpireDatetime ?? DateTime.UtcNow.AddHours(8)).AddDays(Convert.ToInt32(days));
            }
        }

        private void OnSetEmptyStringCommand(TextBox tb) {
            if (!HasRelation)
                tb.Text = String.Empty;
        }

        private void OnSameAboveCommand(TextBox tb) {
            tb.Text = AgentDtlResult.wTel;
        }

        private void OnDeleteCommand() {
        }

        private void OnEditIOUContractNoCommand() {
            try {
                if ((AgentDtlResult.wIOUContractNo ?? "") != "") {
                    if (MessageBox.Show(Lang.global_txtAskConfirmCancelIOUContractNo, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        IOUContractNoAgentCode = "";
                        IOUContractNoCode = "";
                        IOUContractNoSuffix = "";
                        AgentDtlResult.wIOUContractNo = "";
                        IOUContractNoSuffix_IsEnabled = false;
                    }
                } else {
                    if (MessageBox.Show(Lang.global_txtAskConfirmNewIOUContractNo, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        IOUContractNoAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                        IOUContractNoCode = "LANCM";
                        IOUContractNoSuffix = "001";
                        AgentDtlResult.wIOUContractNo = IOUContractNoAgentCode + "-" + (IOUContractNoCode ?? "").Trim().ToUpper() + "-" + IOUContractNoSuffix;
                        IOUContractNoSuffix_IsEnabled = true;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnEditCrContractNoCommand() {
            try {
                if ((AgentDtlResult.wLvl2CreditContractNo ?? "") != "") {
                    if (MessageBox.Show(Lang.global_txtAskConfirmCancelIOUContractNo, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        CrContractNoAgentCode = "";
                        CrContractNoCode = "";
                        CrContractNoSuffix = "";
                        AgentDtlResult.wLvl2CreditContractNo = "";
                        CrContractNoSuffix_IsEnabled = false;
                    }
                } else {
                    if (MessageBox.Show(Lang.global_txtAskConfirmNewCrContractNo, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        CrContractNoAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                        CrContractNoCode = "LANCM";
                        CrContractNoSuffix = "001";
                        AgentDtlResult.wLvl2CreditContractNo = CrContractNoAgentCode + "-" + (CrContractNoCode ?? "").Trim().ToUpper() + "-" + CrContractNoSuffix;
                        CrContractNoSuffix_IsEnabled = true;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnContractNo_LostFocusCommand(TextBox tb) {
            try {
                string _1stWord = "", _2ndWord = "";
                int _1stHypenPost = 0, _2ndHypenPost = 0, _IOUContractNoLength = 0, _CrContractNoLength = 0;

                if (tb.Name == "tbIOUContractNoCode") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wIOUContractNo)) {
                        _IOUContractNoLength = AgentDtlResult.wIOUContractNo.Length;
                        _1stHypenPost = AgentDtlResult.wIOUContractNo.IndexOf("-");
                        _2ndHypenPost = AgentDtlResult.wIOUContractNo.LastIndexOf("-");
                        _1stWord = AgentDtlResult.wIOUContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));

                        if ((_2ndHypenPost + 1) <= _IOUContractNoLength) {
                            _2ndWord = AgentDtlResult.wIOUContractNo.Substring((_2ndHypenPost + 1), (_IOUContractNoLength - (_2ndHypenPost + 1)));
                            IOUContractNoSuffix_IsEnabled = true;
                        }
                    }

                    AgentDtlResult.wIOUContractNo = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo + "-" + IOUContractNoCode.Trim().ToUpper() + "-" + _2ndWord;
                }

                if (tb.Name == "tbCashIOUContractNoCode") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wCashIOUContractNo)) {
                        _IOUContractNoLength = AgentDtlResult.wCashIOUContractNo.Length;
                        _1stHypenPost = AgentDtlResult.wCashIOUContractNo.IndexOf("-");
                        _2ndHypenPost = AgentDtlResult.wCashIOUContractNo.LastIndexOf("-");
                        _1stWord = AgentDtlResult.wCashIOUContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));
                    }

                    AgentDtlResult.wCashIOUContractNo = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo + "-" + CashIOUContractNoCode.Trim().ToUpper() + "-" + CashIOUContractNoSuffix;
                }

                if (tb.Name == "tbIOUContractNoSuffix") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wIOUContractNo)) {
                        _IOUContractNoLength = AgentDtlResult.wIOUContractNo.Length;
                        _1stHypenPost = AgentDtlResult.wIOUContractNo.IndexOf("-");
                        _2ndHypenPost = AgentDtlResult.wIOUContractNo.LastIndexOf("-");
                        _1stWord = AgentDtlResult.wIOUContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));
                        _2ndWord = AgentDtlResult.wIOUContractNo.Substring((_2ndHypenPost + 1), (_IOUContractNoLength - (_2ndHypenPost + 1)));
                    }

                    if ((_2ndHypenPost - _1stHypenPost) == 1) {
                        IOUContractNoCode_IsEnabled = true;
                        _1stWord = "";
                    }

                    AgentDtlResult.wIOUContractNo = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo + "-" + _1stWord + "-" + IOUContractNoSuffix;
                }
                if (tb.Name == "tbCrContractNoCode") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wLvl2CreditContractNo)) {
                        _CrContractNoLength = AgentDtlResult.wLvl2CreditContractNo.Length;
                        _1stHypenPost = AgentDtlResult.wLvl2CreditContractNo.IndexOf("-");
                        _2ndHypenPost = AgentDtlResult.wLvl2CreditContractNo.LastIndexOf("-");
                        _1stWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));

                        if ((_2ndHypenPost + 1) <= _CrContractNoLength) {
                            _2ndWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_2ndHypenPost + 1), (_IOUContractNoLength - (_2ndHypenPost + 1)));
                            CrContractNoSuffix_IsEnabled = true;
                        }
                    }

                    AgentDtlResult.wLvl2CreditContractNo = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo + "-" + CrContractNoCode.Trim().ToUpper() + "-" + _2ndWord;
                }

                if (tb.Name == "tbCrContractNoSuffix") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wLvl2CreditContractNo)) {
                        _CrContractNoLength = AgentDtlResult.wLvl2CreditContractNo.Length;
                        _1stHypenPost = AgentDtlResult.wLvl2CreditContractNo.IndexOf("-");
                        _2ndHypenPost = AgentDtlResult.wLvl2CreditContractNo.LastIndexOf("-");
                        _1stWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));
                        _2ndWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_2ndHypenPost + 1), (_CrContractNoLength - (_2ndHypenPost + 1)));
                    }

                    if ((_2ndHypenPost - _1stHypenPost) == 1) {
                        CrContractNoCode_IsEnabled = true;
                        _1stWord = "";
                    }

                    AgentDtlResult.wIOUContractNo = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo + "-" + _1stWord + "-" + IOUContractNoSuffix;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnSMSSameAboveCommand(string value) {
            try {
                CountryCode_wTelSMS = value;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnSimilarAgentExistsCommand(TextBox tb) {
            try {
                string _agentCode = "";
                int _groupNoLen = 3;
                string _lineGrp = AgentDtlResult.wLineGrp ?? "";
                string _agentCodeFormatTemplate = SysInfo.GetLoginInfoCtrlParam("AGENTCODE_FORMAT_GROUP" +
                                ((LoginInfo.wExtLineGrp ?? "").Contains('|' + _lineGrp + '|') ? '_' + _lineGrp : "")) ?? "";
                __chkDuplicateType = "";

                if (tb.Name == "tbTel") {
                    if (AgentDtlResult.wType == "AUTH") {
                        tb.Text = new Regex(@"[^0-9+,]*").Replace(tb.Text, "");
                    }
                }

                if (tb.Name == "tbGroupNo" && _lineGrp != "V" || (tb.Name == "tbGroupNo" && _lineGrp == "V" && AgentDtlResult.wAgentLevel < 3) || tb.Name == "tbAgentNo") {
                    if (__isNew && AgentDtlResult.wGroupNo != "") {
                        if (Regex.IsMatch(AgentDtlResult.wGroupNo, @"^[0-9]+$")) {
                            string _tempGroupNo = ("000" + AgentDtlResult.wGroupNo);
                            AgentDtlResult.wGroupNo = _tempGroupNo.Substring(_tempGroupNo.Length - _groupNoLen, _groupNoLen);
                        }
                    }
                    _agentCode = AgentDtlResult.wGroupNo + (AgentDtlResult.wAgentNo ?? "").ToUpper();
                    AgentDtlResult.wAgentNo = (AgentDtlResult.wAgentNo ?? "").ToUpper();
                    AgentDtlResult.wAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                    if (_agentCodeFormatTemplate != "" && __agentType == "AGENT" && __needGroupNo == "Y" && AgentDtlResult.wIsShareGrp != 'Y') {
                        string _sCode = "";
                        if (!string.IsNullOrEmpty(AgentDtlResult.wAgentNo))
                            _sCode = AgentDtlResult.wAgentNo;
                        if (_sCode.Substring(0, 1).ToUpper() == "V")
                            _sCode = _sCode.Substring(1, _sCode.Length - 1);

                        AgentDtlResult.wAgentCode_Old = (AgentDtlResult.wShareGrp + _sCode).ToUpper();
                    }
                    if (__isNew && __agentType != "NewAuthorize") {
                        CheckSameAgentCode(_agentCode, AgentDtlResult.wAgentCode_Old);
                    }
                    __chkDuplicateType = "wAgentCode";
                } else if (tb.Name == "tbAgentCode_Old") {
                    if (__isNew) {
                        _agentCode = AgentDtlResult.wAgentCode_Old.ToUpper();
                        if (__agentType != "NewAuthorize") {
                            CheckSameAgentCode(_agentCode, "");
                        }
                        AgentDtlResult.wAgentCode_Old = (AgentDtlResult.wAgentCode_Old ?? "").ToUpper();
                        __chkDuplicateType = "wAgentCode_Old";
                    } else { return; }
                } else if (tb.Name == "tbCName")
                    __chkDuplicateType = "wCName";
                else if (tb.Name == "tbEName")
                    __chkDuplicateType = "wEName";
                else if (tb.Name == "tbTel")
                    __chkDuplicateType = "wTel";
                else if (tb.Name == "tbTelSMS")
                    __chkDuplicateType = "wTelSMS";
                else if (tb.Name == "tbIDNo")
                    __chkDuplicateType = "wIDNo";
                else
                    __chkDuplicateType = "";

                if (__isNew) {
                    LoadAgentExists(__chkDuplicateType, tb.Text, -1);
                } else {
                    LoadAgentExists(__chkDuplicateType, tb.Text, AgentDtlResult.RowID);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddTelCommand() {
            //UcTelInputVM.AddData(new GetUsrSMSTel_ByAgentCodeInResult() { wDialCode = "86", wCountryCode = "CHN", wType = AgentDtlResult.wType, wAgentCodeIn = AgentDtlResult.wAgentCodeIn,SMSGrp = "TEL_GRP_TEL", wSunBinding = 'N', wIsIVR = 'N' });    //wSMSGrp = "TEL_GRP_TEL", wSunBinding = 'N', wIsIVR = 'N'
            UcTelInputVM.AddData(new UcTelInputModel() { wDialCode = "86", wCountryCode = "CHN", wSMSGrpDisplay = "TEL_GRP_TEL" });
        }
        private void OnShowTelCommand() {
            __PageAgentCodeIn = AgentDtlResult.wAgentCodeIn;
            SearchStr = "編輯戶口 - 電話號碼";
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { });
            SearchStr = "";
        }

        private void OnShowMTBTelCommand() {
            __PageAgentCodeIn = AgentDtlResult.wAgentCodeIn;
            SearchStr = "編輯戶口 - MTB SMS";
            Check_ActionCodeProcess("MTB_SMS", new ModelBase() { });
            SearchStr = "";
        }

        private void OnAddSMSTelCommand() {
            UcTelVM.AddCommand(new SMSTelModel() { wDialCode = "86", wCountryCode = "CHN", SMS_GRP_AGENTUPD = 'A' });
        }

        private void OnAddMTBSMSTelCommand() {
            MTBTelData.Add(new MTBTelInputModel() { wDialCode = "86", wCountryCode = "CHN", wSMSGrpDisplay = "SMS_GRP_MTB" });
        }


        private void OnChangeIVRPwdCommand() {
            try {
                if (!__isNew && (__orgStatus == 'I' || __orgStatus == 'T')) {
                    ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                } else {
                    Check_ActionCodeProcess("CLICK_RESET", new ModelBase(), ViewModelCode.IVR);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnResetIVRPwdAuthCommand() {
            try {
                if (!__isNew && (__orgStatus == 'I' || __orgStatus == 'T')) {
                    ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                } else {
                    Check_ActionCodeProcess("CLICK_FIRST_SET", new ModelBase(), ViewModelCode.IVR);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnCreateBTMCardCommand() {
            GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.NewMemberCardLstView", "MEMBERCARD_RTN",
                           new PopupEmptyMemberCardListModel {
                               bAgentCodeIn = _oldAgent.wAgentCodeIn,
                               bActionType = ActionType.INSERT,
                               bData = _oldAgent
                           },
                           true, ActionType.EDIT, true, false);

            ChangeCreateBTMCardVisibility = Visibility.Collapsed;
        }

        private void OnAddEditAgentExtMembershipCommand() {
            GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
            ModelBase _param = new ModelBase() { bData = _oldAgent, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.AGENTDTL, bRowID = _oldAgent.RowID, bAgentCodeIn = _oldAgent.wAgentCodeIn };
            CreatePopup(typeof(AgentExtMembershipView), "", _param, true, ActionType.EDIT);
        }

        private void OnAddEditAgentSMSMessageSetCommand() {
            GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.AGENTSMSMESSAGE, bRowID = _oldAgent.RowID, bType = AgentDtlResult.wType == "AUTH" ? "EditAuthSMSTypeSet" : "", bMsg = UpLvAgent.wCName, bAgentCodeIn = AgentDtlResult.wAgentCodeIn };
            CreatePopup(typeof(AgentSMSMessageView), "", _param, true, ActionType.UPDATE);
        }

        private void OnAddEditAgentSMSMessageWithTelSetCommand() {
            GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
            ModelBase _param = new ModelBase() { bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.AGENTSMSMESSAGEWITHTEL, bRowID = _oldAgent.RowID, bAgentCodeIn = AgentDtlResult.wAgentCodeIn };
            CreatePopup(typeof(AgentSMSMessageWithTelView), "", _param, true, ActionType.UPDATE);
        }

        private void OnChangeAddressCommand(string pAddressType) {
            if (pAddressType == null)
                return;

            switch (pAddressType) {
                //國籍
                case "NATIONALITY":
                    ModelBase _cparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.Nationality,
                            wCode = AgentDtlResult.wNationality ?? "",
                            wCName = AgentDtlResult.wNationalityDesc ?? "",
                            wCountryCode = ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeNationality", _cparam);
                    break;
                case "BIRTHNATIONALITY":
                    if (UcNationVM.EnteredCountry.wCountryCode == "CHN") {
                        ModelBase _bparam = new ModelBase() {
                            bData = new PopupAddressModel {
                                AddressType = AddressType.BirthNationality,
                                //wCode = AgentDtlResult.wProvince ?? "",
                                //wCName = AgentDtlResult.wProvinceDesc ?? "",
                                //wCountryCode = AgentDtlResult.wNationality ?? ""
                                wCode = UcNationVM.EnteredProvince.wCountryCode ?? "",
                                wCName = UcNationVM.EnteredProvince.wCName ?? "",
                                wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? ""
                            },
                            bFunctionCd = ViewModelCode.POPUPADDRESS
                        };
                        CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeProvince", _bparam);
                    }
                    break;
                case "PLACEOFISSUE":
                    ModelBase _iparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.PlaceOfIssue,
                            wCode = AgentExtResult.wPlaceOfIssue ?? "",
                            wCName = AgentExtResult.wPlaceOfIssueDesc ?? "",
                            wCountryCode = ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangePlaceOfIssue", _iparam);
                    break;
                case "ADDRESS":
                    ModelBase _aparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.Address,
                            wCName = AgentDtlResult.wAddress,
                            //wCountryCode = AgentDtlResult.wNationality ?? ""
                            wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _aparam);
                    break;
                case "PROVINCE":
                    ModelBase _provinceparam = new ModelBase() {
                        bData = new PopupAddressModel {
                            AddressType = AddressType.Province,
                            //wCode = AgentExtResult.wProvinceCode ?? "",
                            //wCName = AgentExtResult.wProvinceDesc ?? "",
                            //wCountryCode = AgentDtlResult.wNationality ?? ""
                            wCode = UcNationVM.EnteredProvince.wCountryCode ?? "",
                            wCName = UcNationVM.EnteredProvince.wCName ?? "",
                            wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? ""
                        },
                        bFunctionCd = ViewModelCode.POPUPADDRESS
                    };
                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _provinceparam);
                    break;
                case "CITY":
                    if (!string.IsNullOrEmpty(AgentExtResult.wProvinceCode)) {
                        ModelBase _cityparam = new ModelBase() {
                            bData = new PopupAddressModel {
                                AddressType = AddressType.City,
                                //wCode = AgentExtResult.wCityCode ?? "",
                                //wCName = AgentExtResult.wCityDesc ?? "",
                                //wCountryCode = AgentDtlResult.wNationality ?? "",
                                //wRefCode = AgentExtResult.wProvinceCode
                                wCode = UcNationVM.EnteredCity.wCountryCode ?? "",
                                wCName = UcNationVM.EnteredCity.wCName ?? "",
                                wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? "",
                                wRefCode = UcNationVM.EnteredProvince.wCountryCode
                            },
                            bFunctionCd = ViewModelCode.POPUPADDRESS
                        };
                        CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _cityparam);
                    }
                    break;
                case "COUNTY":
                    if (!string.IsNullOrEmpty(AgentExtResult.wCityCode)) {
                        ModelBase _cityparam = new ModelBase() {
                            bData = new PopupAddressModel {
                                AddressType = AddressType.County,
                                //wCode = AgentExtResult.wCountyCode ?? "",
                                //wCName = AgentExtResult.wCountyDesc ?? "",
                                //wCountryCode = AgentDtlResult.wNationality ?? "",
                                //wRefCode = AgentExtResult.wCityCode,
                                wCode = UcNationVM.EnteredCity.wCountryCode ?? "",
                                wCName = UcNationVM.EnteredCity.wCName ?? "",
                                wCountryCode = UcNationVM.EnteredCountry.wCountryCode ?? "",
                                wRefCode = UcNationVM.EnteredCity.wCountryCode
                            },
                            bFunctionCd = ViewModelCode.POPUPADDRESS
                        };
                        CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _cityparam);
                    }
                    break;
                case "STREET":
                    if (!string.IsNullOrEmpty(AgentExtResult.wCountyCode)) {
                        ModelBase _streetparam = new ModelBase() {
                            bData = new PopupAddressModel {
                                AddressType = AddressType.Street,
                                wCode = AgentExtResult.wStreetCode ?? "",
                                wCName = AgentExtResult.wStreetDesc ?? "",
                                wCountryCode = AgentDtlResult.wNationality ?? "",
                                wRefCode = AgentExtResult.wCountyCode
                            },
                            bFunctionCd = ViewModelCode.POPUPADDRESS
                        };
                        CreatePopup(typeof(RollsMary.Base.View.Popup.PopupAddressView), "ChangeAddress", _streetparam);
                    }
                    break;
            }
        }


        private void LoadData() {
            if (__isNew) {
                Set_CommandEnable(CommandLst.AddCommand, false);

                if (UpLvAgent.RowID > 0) {
                    __thisLv = (Convert.ToInt32(UpLvAgent.wAgentLevel) + 1);
                    __Level_wo_ShareGrp = Convert.ToInt16(__thisLv) - (UpLvAgent.wShareLevel ?? 1);
                }

                //Reset 借貸合同號
                IOUContractNoAgentCode = "";
                IOUContractNoCode = "";
                IOUContractNoSuffix = "";

                //Reset 二級授信合同號
                CrContractNoAgentCode = "";
                CrContractNoCode = "";
                CrContractNoSuffix = "";

                //Reset個人借貸合同號
                CashIOUContractNoAgentCode = "";
                CashIOUContractNoCode = "";
                CashIOUContractNoSuffix = "";
                // Get GroupNo Setting
                __needGroupNo = SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_AGENT_GROUPNO" +
                                ((LoginInfo.wExtLineGrp ?? "").Contains('|' + UpLvAgent.wLineGrp + '|') ? '_' + UpLvAgent.wLineGrp : "")) ?? "N";
                AgentDtlResult = new GetAgent_ByKeyResult() {
                    RowID = 0,
                    wStatus = 'A',
                    wType = __agentType,
                    wCompNo = LoginInfo.wCompNo,
                    wSex = 'M',
                    wLang1 = "CN",
                    wLang2 = "EN",
                    wIDType = "ID",
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wGroupNo = (__agentType == "STORE") ? "" : ((__needGroupNo == "Y") ? UpLvAgent.wGroupNo : ""),
                    wAgentNo = "",
                    wAgentCodeIn = ".",
                    wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn,
                    wAgentLevel = __thisLv,
                    wRelateAgentCodeIn = "",
                    wAccountType = "1",
                    //wAccountType = "N01",
                    wStoreLock = 'N',
                    wStoreNegative = 'N',
                    wStoreNoInt = "N",
                    wCreateDate = LoginInfo.wInputDate ?? DateTime.Now.Date,
                    wIsShareGrp = __thisLv == 2 ? 'Y' : 'N',
                    wShareLevel = UpLvAgent.wShareLevel,
                    wShareGrp = UpLvAgent.wShareGrp,
                    wLineGrp = UpLvAgent.wLineGrp,
                    wCanBeElite = ' ',
                    wIsInterestedInGoft = ' ',
                    wIsBindingMobileSunApps = ' ',
                    wIsNameCardProvided = ' ',
                    wOverseasVIPExp = ' ',
                    wOverseasVIPExpDtl = "",
                    wSpokenLang = "",
                    wSpokenOther = "",
                    wWrittenLang = "",
                    wContactMethod = "",
                    wAgentType = "",
                    wLevelType = "",
                    wHoldStoreCashChip = 0,
                    wStoreNegativeAmt = 0,
                    wIOUContractNo = "",
                    wCashIOUContractNo = "",
                    wIsDirectCreditAcc = 'N',
                    wNoIVR = "N",
                    wTelebetCurrCode = "CNY",
                    wTelbCashType = "CREDIT"
                };

                #region Init AgentExt Model
                AgentExtResult = new GetAgentExtByAgentCodeInResult {
                    wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                    wMarketLevelType = "EMPTY",
                    wBindingSunAppTel = "",
                    wStoreOutOneTimeLimitAmt = Decimal.Zero,
                    wStoreOutPeriodLimitAmt = Decimal.Zero,
                    wSunAppTransferLimit = 1000000,
                    wIsSunAppTransfer = "Y",
                    wIsCFTransfer = "N",
                    wAuRemark = 'N',
                    wIsSpecialCreateAcct = "N",
                    wIsSpecialCreateQualified = "I",
                    wReferrerProfileRID = 0
                };



                #endregion

                if (__agentType != "STORE" && __needGroupNo == "Y" && !string.IsNullOrEmpty(AgentDtlResult.wGroupNo))
                    __UpLvAgentGroupNo = AgentDtlResult.wGroupNo;

                //授權人
                if (__key == "NewAuthorize") {
                    AgentDtlResult.wType = "AUTH";
                    AgentDtlResult.wGroupNo = UpLvAgent.wGroupNo;
                    AgentDtlResult.wAgentNo = UpLvAgent.wAgentNo;
                    AgentDtlResult.wAgentCode = UpLvAgent.wAgentCode;
                    AgentDtlResult.wAgentCode_Src = UpLvAgent.wAgentCode_Src;
                    AgentDtlResult.wAgentCode_Old = UpLvAgent.wAgentCode_Old;
                    AgentDtlResult.wAgentCode_Display = UpLvAgent.wAgentCode_Display;
                    AgentDtlResult.wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn;
                    AgentDtlResult.wAgentLevel = UpLvAgent.wAgentLevel;
                    AgentDtlResult.wStoreLock = 'N';
                    AgentDtlResult.wStoreNegative = 'N';
                    //AgentDtlResult.wStoreNoInt = "N";
                    //AgentDtlResult.wStoreNegativeAmt = 0;
                    ////tbAgentCode.IsReadOnly = true;
                    //tblblUpLvAgent.Text = Lang.txtAgent + " : ";
                } else if (__key == "New2ndShareHolderGroup") {
                    AgentDtlResult.wGroupNo = "";
                    AgentDtlResult.wIsShareGrp = 'Y';
                    AgentDtlResult.wShareLevel = UpLvAgent.wShareLevel + 1;
                } else if (__key == "AgentSummary") {
                    //已賦值
                    //Agent.wUpLvlAgentCodeIn = (Param.ReturnKey as spqGetAgentByAgentCodeResult).wAgentCodeIn;
                }

                if (UpLvAgent.wAgentLevel.Equals("1")) {
                    AgentDtlResult.wIsShareGrp = 'Y';
                }

                AgentDtlResult.wEliteMember = "";
                //OP#12731 - 代理,玩家及股東級別
                //20180130 - 將不會上Live因此Comment
                //AgentAccountTypeLst = Share.Global.OptionLst.AgentAccountTypeLst.GamblersOptions;
                LoadLookup();

                IsNewFormatAgentCodeLineGrpVList = new ObservableCollection<mSysTableModel>(SysInfo.mSysTable.Where(x => x.wItemCode == "CHK_AGENTCODE_V" && x.wValue == "Y"));

                SetControlState();
                //OnViewModelInitDone();
                RaisePropertyChanged("btnGenWebPWContent");

                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>();
                UsrSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
                UsrSMSTel_ByUser_Display = new List<SMSTelModel>();
                UsrSMSTel_ByAgentCodeIn_Display = new List<UcTelInputModel>();
                UsrMTBSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
                UsrMTBSMSTel_ByAgentCodeIn_Display = new List<MTBTelInputModel>();


                UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);
                UcTelInputVM.InputDataList = new ObservableCollection<dynamic>(UsrSMSTel_ByAgentCodeIn_Display);
                MTBTelData = new ObservableCollection<dynamic>(UsrMTBSMSTel_ByAgentCodeIn_Display);

                foreach (SMSTelModel model in UcTelVM.TelData)
                    __TelData.Add(new SMSTelModel {
                        wTel = model.wTel,
                        wDialCode = model.wDialCode,
                        wSeq = model.wSeq,
                        SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
                        SMS_GRP_AGENTUPD = model.SMS_GRP_AGENTUPD,
                        SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
                        SMS_GRP_BOOKING = model.SMS_GRP_BOOKING,
                        SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = model.SMS_GRP_IOU,
                        SMS_GRP_OTHER = model.SMS_GRP_OTHER,
                        SMS_GRP_PROMO = model.SMS_GRP_PROMO,
                        SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = model.SMS_GRP_STORE,
                        SMS_GRP_MTHINT = model.SMS_GRP_MTHINT,
                        SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
                        wCountryCode = model.wCountryCode
                    });

                UsrSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>();
                UsrSMSTel_ByAgentCodeIn_Display = new List<UcTelInputModel>();


                UcTelInputVM.InputDataList = new ObservableCollection<dynamic>(UsrSMSTel_ByAgentCodeIn_Display);

                UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>();

                foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                    if (item.Key != "SMS_GRP_MTB") {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A' });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A' });
                    }
                    //UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_SC", wStatus = 'T' });
                }


                if (UsrSMSGroupSet.Where(s => s.wOutputType == "SMS_SC").Count() == 0) {
                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_SC", wStatus = 'T' });
                    }
                }


                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));
                UcTelVM.SCSMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_SC"));
                UcTelVM.SMSCRMData = new List<object>();
                UcTelVM.SMSEXPData = new List<object>();
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SMSData)
                    __SMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_UO", wStatus = result.wStatus });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.AppData)
                    __AppData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "APP_UO", wStatus = result.wStatus });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SCSMSData)
                    __SCSMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_SC", wStatus = result.wStatus });

                LoadCRMAgentSMSPreference("");
                UcNationVM.LoadNationData(AgentNation, string.Empty, string.Empty, string.Empty);
                SetAgentCreateState();
                //if (__agentType == "AUTH") {
                //    GetAgentSunAppsAuth("0");
                //}


            } else {
                var param = ((EditAgentMessage)ParamIn);
                //load agent
                LoadAgent(param.RowId, param.UpLvlAgentCodeIn);
            }


        }

        private void AgentDtlResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            //2020-03-13 OP#37134 check黑名單 
            if (PageActionType == ActionType.INSERT) {
                if (e.PropertyName == "wCName" || e.PropertyName == "wIDNo" || e.PropertyName == "wBirthDate") {
                    if (!string.IsNullOrEmpty(AgentDtlResult.wCName) && (!string.IsNullOrEmpty(AgentDtlResult.wIDNo) || AgentDtlResult.wBirthDate != null)) {
                        LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, "CREATE_ACCOUNT", "", null, AgentDtlResult.wCName, AgentDtlResult.wIDNo, AgentDtlResult.wBirthDate);
                    }
                }
            }

            List<string> _AuthList = new List<string> {
                "wFormNumber","wIOUContractNo", "wIsShareGrp", "wLvl2CreditContractNo", "wNickName", "wCreateDate", "wShareJoinDate", "wCName",
                "wPinyin", "wSex", "wBirthDate", "wAgentType", "wLevelType", "wAcctTpe", "wAppliedBy", "wLang1", "wAccountType", "wWrittenLang",
                "wContactMethod", "wStatus", "wTerminateDate", "wTel", "wTelOther", "wNationality", "wCounty", "wCity", "wAddress", "wStoreLock",
                "wStockNoInt", "wNoIVR", "wStoreNegative", "wStoreNegativeAmt","wCompNo","wGroupNo","wAgentNo","wAgentCode","wAgentCode_Old",
                "wCreateDate","wShareJoinDate","wEName", "wPercentAgent","wPercentPlayer","wHoldStoreCashChip","wProvince",
                "wAuthIdentity","wAuComm","wAuExp","wAuIOU","wAuRoom","wAuStore","wAuTicket","wAuShopping","wAuOther","wAuOtherRemark"};

            if (_AuthList.Contains(e.PropertyName)) {
                __IsAuthNeeded = true;
            }

            //20201211 Check Sensitive data change
            //List<string> _AuthList = new List<string> {
            //    __IsSensitiveField
            //}
        }

        private void AgentExtResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            List<string> _AuthList = new List<string> { "wSmallAmount", "wRoll", "wRollSMSUnderAgent", "wBindingSunAppTel", "wIsSupremacy", "wInternalUse",
                "wLabelCashSecretPlay", "wLabelCreditSecretPlay", "wLabelIsFreeMargin", "wIsExtGrp", "wSunAppTransferLimit", "wIsSunAppTransfer", "wIsCFTransfer"};

            if (_AuthList.Contains(e.PropertyName))
                __IsAuthNeeded = true;
        }

        private void UcNationVMCountry_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "EnteredCountry") {
                if (UcNationVM.EnteredCountry != null && AgentExtResult != null && AgentDtlResult != null) {
                    if (UcNationVM.EnteredCountry.wCountryCode != "CHN" && UcNationVM.EnteredCountry.wCountryCode != null) {
                        AgentExtResult.wProvinceCode = "";
                        AgentExtResult.wProvinceDesc = "";
                        AgentDtlResult.wProvince = "";
                        AgentDtlResult.wProvinceDesc = "";
                        AgentExtResult.wCityCode = "";
                        AgentExtResult.wCityDesc = "";
                        AgentExtResult.wCountyCode = "";
                        AgentExtResult.wCountyDesc = "";
                        AgentExtResult.wStreetCode = "";
                        AgentExtResult.wStreetDesc = "";

                        AgentExtResult_ORG.wProvinceCode = "";
                        AgentExtResult_ORG.wProvinceDesc = "";
                        AgentDtlResult_ORG.wProvince = "";
                        AgentDtlResult_ORG.wProvinceDesc = "";
                        AgentExtResult_ORG.wCityCode = "";
                        AgentExtResult_ORG.wCityDesc = "";
                        AgentExtResult_ORG.wCountyCode = "";
                        AgentExtResult_ORG.wCountyDesc = "";
                        AgentExtResult_ORG.wStreetCode = "";
                        AgentExtResult_ORG.wStreetDesc = "";
                    }

                    //AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";//Save的时候有赋值了
                }
            }
            //if (UcNationVM.EnteredProvince != null && AgentDtlResult != null) {

            //    AgentDtlResult.wProvince = UcNationVM.EnteredProvince.wCountryCode ?? "";
            //    AgentDtlResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName ?? "";
            //}

            //if (UcNationVM.EnteredCity != null && AgentExtResult != null) {
            //    AgentExtResult.wCityCode = UcNationVM.EnteredCity.wCountryCode ?? "";
            //    AgentExtResult.wCityDesc = UcNationVM.EnteredCity.wCName ?? "";
            //}

            //if (UcNationVM.EnteredCounty != null && AgentExtResult != null) {
            //    AgentExtResult.wCountyCode = UcNationVM.EnteredCounty.wCountryCode ?? "";
            //    AgentExtResult.wCountyDesc = UcNationVM.EnteredCounty.wCName ?? "";
            //}
        }

        private async void LoadUsrSMSGeoupSet(string pAgentCodeIn) {
            GetUsrSMSGroupSetRp _rp = await _repository.GetUsrSMSGroupSetAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>(_rp.wLst);
                } else {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSetResult>();

                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', wAgentCodeIn = pAgentCodeIn });
                    }
                }

                if (UsrSMSGroupSet.Where(s => s.wOutputType == "SMS_SC").Count() == 0) {
                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_SC", wStatus = 'T', wAgentCodeIn = pAgentCodeIn });
                    }
                }

                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO" && q.wSMSGrp != "SMS_GRP_TELEBET"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO" && q.wSMSGrp != "SMS_GRP_TELEBET"));
                UcTelVM.SCSMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_SC"));
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SMSData)
                    __SMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.AppData)
                    __AppData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "APP_UO", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });
                foreach (GetUsrSMSGroupSetResult result in UcTelVM.SCSMSData)
                    __SCSMSData.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = result.wSMSGrp, wOutputType = "SMS_SC", wStatus = result.wStatus, wAgentCodeIn = result.wAgentCodeIn });

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadUsrSMSTel_ByAgentCodeIn(string pAgentCodeIn) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = await _repository.GetUsrSMSTel_ByAgentCodeInAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            //if (_rp.msg == "OK") {
            //    UcTelInputVM.InputDataList = new DataList<GetUsrSMSTel_ByAgentCodeInResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderByDescending(o => o.wIsIVR == 'Y').ThenBy(x => x.wSeq).ToList());
            //    foreach (GetUsrSMSTel_ByAgentCodeInResult result in _rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderByDescending(o => o.wIsIVR == 'Y').ThenBy(x => x.wSeq).ToList())
            //        __SMSInputDataList.Add(new GetUsrSMSTel_ByAgentCodeInResult { wDialCode = result.wDialCode, wSeq = result.wSeq, wSMSGrp = result.wSMSGrp, wTel = result.wTel, wType = result.wType, wUserLineGrp = result.wUserLineGrp, wSunBinding = result.wSunBinding, wIsIVR = result.wIsIVR });
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            //}

            if (_rp.msg == "OK") {
                UsrSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("TEL_")).OrderByDescending(o => o.wSMSGrp == "TEL_GRP_OTHERS").ToList());
                UsrSMSTel_ByAgentCodeIn_Display = new List<UcTelInputModel>();
                int tmpSeq = 0;
                foreach (var item in UsrSMSTel_ByAgentCodeIn) {
                    var _DisplayData = UsrSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                    if (!_DisplayData.Any()) {
                        Console.WriteLine(item.wTel.ToString());
                        UsrSMSTel_ByAgentCodeIn_Display.Add(new UcTelInputModel() {
                            wTel = item.wTel,
                            wDialCode = item.wDialCode,
                            wCountryCode = item.wCountryCode,
                            wSeq = item.wSeq == 0 ? 1 : item.wSeq,
                            wSMSGrpDisplay = (item.wSMSGrp == "TEL_GRP_TEL" || item.wSMSGrp == "TEL_GRP_APP") ? "TEL_GRP_TEL" : "TEL_GRP_OTHERS",
                            TEL_GRP_APP = 'T',
                            TEL_GRP_TEL = 'T',
                            TEL_GRP_OTHERS = 'T'
                        });

                    }

                    PropertyInfo _propInfo = typeof(UcTelInputModel).GetProperty(item.wSMSGrp);
                    _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UcTelInputVM.InputDataList = new ObservableCollection<dynamic>(UsrSMSTel_ByAgentCodeIn_Display.OrderBy(x => x.wSeq).ThenByDescending(o => o.TEL_GRP_TEL == 'A').ThenBy(q => q.wDialCode).ThenBy(q => q.wTel));


                foreach (UcTelInputModel model in UcTelInputVM.InputDataList)
                    __IVRTelData.Add(new UcTelInputModel {
                        wTel = model.wTel,
                        wDialCode = model.wDialCode,
                        wSeq = model.wSeq == 0 ? 1 : model.wSeq,
                        TEL_GRP_APP = model.TEL_GRP_APP,
                        TEL_GRP_OTHERS = model.TEL_GRP_OTHERS,
                        TEL_GRP_TEL = model.TEL_GRP_TEL,
                        wCountryCode = model.wCountryCode
                    });

                UsrMTBSMSTel_ByAgentCodeIn_Display = new List<MTBTelInputModel>();


                UsrMTBSMSTel_ByAgentCodeIn = new DataList<GetUsrSMSTel_ByAgentCodeInResult>(_rp.wLst.Where(w => w.wSMSGrp == "SMS_GRP_MTB").OrderByDescending(o => o.wSMSGrp == "SMS_GRP_MTB").ToList());

                tmpSeq = 0;
                foreach (var MTBItem in UsrMTBSMSTel_ByAgentCodeIn) {
                    var _DisplayData = UsrMTBSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == MTBItem.wTel && q.wDialCode == MTBItem.wDialCode);
                    if (!_DisplayData.Any()) {
                        //      Console.WriteLine(item.wTel.ToString());
                        UsrMTBSMSTel_ByAgentCodeIn_Display.Add(new MTBTelInputModel() {
                            wTel = MTBItem.wTel,
                            wDialCode = MTBItem.wDialCode,
                            wCountryCode = MTBItem.wCountryCode,
                            wSeq = MTBItem.wSeq == 0 ? 1 : MTBItem.wSeq,
                            wSMSGrpDisplay = MTBItem.wSMSGrp

                        });

                    }

                    //    PropertyInfo _propInfo = typeof(MTBTelInputModel).GetProperty(MTBItem.wSMSGrp);
                    //   _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                MTBTelData = new ObservableCollection<dynamic>(UsrMTBSMSTel_ByAgentCodeIn_Display);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }


        private async void LoadUsrSMSTel_ByUser(string pAgentCodeIn) {
            GetUsrSMSTel_ByUserRp _rp = await _repository.GetUsrSMSTel_ByUserAsync(new GetUsrSMSRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());
                OrgUsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUserResult>(_rp.wLst.Where(w => w.wSMSGrp.StartsWith("SMS_")).ToList());

                UsrSMSTel_ByUser_Display = new List<SMSTelModel>();

                foreach (var item in UsrSMSTel_ByUser) {
                    var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                    if (!_DisplayData.Any()) {
                        Console.WriteLine(item.wTel.ToString());
                        UsrSMSTel_ByUser_Display.Add(new SMSTelModel() {
                            wTel = item.wTel, wDialCode = item.wDialCode, wCountryCode = item.wCountryCode, RowID = item.RowID
                        });
                    }


                    PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);
                    if (_propInfo != null) {
                        _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                    }
                }

                UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);




                foreach (SMSTelModel model in UcTelVM.TelData)
                    __TelData.Add(new SMSTelModel {
                        wTel = model.wTel,
                        wDialCode = model.wDialCode,
                        wSeq = model.wSeq == 0 ? 1 : model.wSeq,
                        SMS_GRP_ACCOUNT = model.SMS_GRP_ACCOUNT,
                        SMS_GRP_AGENTUPD = model.SMS_GRP_AGENTUPD,
                        SMS_GRP_COMMISSION = model.SMS_GRP_COMMISSION,
                        SMS_GRP_BOOKING = model.SMS_GRP_BOOKING,
                        SMS_GRP_EXPENSE = model.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = model.SMS_GRP_IOU,
                        SMS_GRP_OTHER = model.SMS_GRP_OTHER,
                        SMS_GRP_PROMO = model.SMS_GRP_PROMO,
                        SMS_GRP_ROLLING = model.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = model.SMS_GRP_STORE,
                        SMS_GRP_MTHINT = model.SMS_GRP_MTHINT,
                        SMS_GRP_TELEBET = model.SMS_GRP_TELEBET,
                        wCountryCode = model.wCountryCode
                    });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }


        private async void LoadAgentHasTran(string pAgentCodeIn) {
            GetAgentAnyTranRp _rp = await _repository.GetAgentAnyTran(new GetAgentAnyTranRt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsBalanceMode = "Y"
            });
            if (_rp.msg == "OK") {
                GetAgentAnyTranResult _data = _rp.wResult;
                __btnDelete_IsEnabled = (_data.wChipTranCnt + _data.wIOUTranCnt + _data.wRollTranCnt + _data.wExpTranCnt + _data.wDownAgentCnt + _data.wOtherCnt == 0);
                DeleteCommand.RaiseCanExecuteChanged();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadAgentRemarkHis(string pAgentCodeIn) {
            GetAgentRemarkHistoryRp _rp = await _repository.GetAgentRemarkHistoryListAsync(new GetAgentRemarkHistoryRt() {
                pAgentCodeIn = pAgentCodeIn,
                pUserRid = LoginInfo.wUserRid,
                pCompNo = LoginInfo.wCompNo
            });
            if (_rp.msg == "OK") {
                AgentRemarkHisList = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(_rp.mLst);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadAgentJunket(string pAgentCodeIn) {
            GetAgentJunketRp _rp = await _repository.GetAgentJunket(new GetByAgentCodeIn() {
                pAgentCodeIn = pAgentCodeIn,
                bPageNum = 1,
                bPageSize = int.MaxValue
            });
            if (_rp.msg == "OK") {
                AgentJunketList = new ObservableCollection<GetAgentJunketResult>(_rp.wLst);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadAgentJunketSales(string pAgentCodeIn) {
            GetAgentJunketSalesRp _rp = await _repository.GetAgentJunketSales(new GetByAgentCodeIn() {
                pAgentCodeIn = pAgentCodeIn,
                bPageNum = 1,
                bPageSize = int.MaxValue
            });
            if (_rp.msg == "OK") {
                AgentJunketSalesList = new ObservableCollection<GetAgentJunketSalesResult>(_rp.wLst);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadAgent(long? id, string upLvlAgentCodeIn) {
            try {
                IsBusy = true;
                GetAgent_ByKeyRp _rp = await _repository.GetAgent_ByKey((ParamIn == null) ? -1 : ((EditAgentMessage)ParamIn).RowId);

                if (_rp != null) {
                    if (_rp.msg == "OK" && _rp.wResult != null) {
                        __isModified = false;
                        AgentDtlResult = _rp.wResult;

                        __orgStatus = _rp.wResult.wStatus;
                        __wAccountType_Org = _rp.wResult.wAccountType;
                        Share.Utils.CopyClassProperties(_rp.wResult, ref __orgAgent);
                        Share.Utils.CopyClassProperties(_rp.wResult, ref __orgAgent2);
                        this.CheckAgentAppForm(AgentDtlResult.wAgentCodeIn);
                        this.CheckAgentQueForm(AgentDtlResult.wAgentCodeIn);
                        this.CheckAgentIsCategoryInActiveWhiteList(AgentDtlResult.wAgentCodeIn);
                        this.ChangeDetailAddressVisibility = AgentDtlResult.wNationality == "CHN" ? Visibility.Visible : Visibility.Collapsed;

                        AgentNation = AgentDtlResult.wNationality;

                        //upload
                        if (!IsNew) {
                            UcPhotoVM1.isVisReadOnly = UcPhotoVM2.isVisReadOnly = UcPhotoVM3.isVisReadOnly = UcPhotoVM4.isVisReadOnly = UcPhotoVM5.isVisReadOnly = UcPhotoVM6.isVisReadOnly = Visibility.Visible;
                            UcPhotoVM1.wRefRID = AgentDtlResult.RowID;
                            UcPhotoVM2.wRefRID = AgentDtlResult.RowID;
                            UcPhotoVM3.wRefRID = AgentDtlResult.RowID;
                            UcPhotoVM4.wRefRID = AgentDtlResult.RowID;
                            UcPhotoVM5.wRefRID = AgentDtlResult.RowID;
                            UcPhotoVM6.wRefRID = AgentDtlResult.RowID;


                            // Set name card Direct Save and Ref ID
                            __UcNameCardVM.directSave = true;
                            __UcNameCardVM.wRefRid = Convert.ToInt64(AgentDtlResult.wAgentCodeIn);
                        }

                        __Level_wo_ShareGrp = Convert.ToInt16(AgentDtlResult.wAgentLevel) - (AgentDtlResult.wShareLevel ?? 1);
                        __sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + AgentDtlResult.wLineGrp + '|') ? "N" : "Y") ?? "N";

                        if (__sunCityline == "Y") {
                            LoadContractno(AgentDtlResult.wIOUContractNo, AgentDtlResult.wCashIOUContractNo);
                        }

                        SetControlState();

                        if ((AgentDtlResult.wType == "AGENT" || AgentDtlResult.wType == "STORE" || AgentDtlResult.wType == "STOREC") && !string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) {
                            LoadAgentHasTran(AgentDtlResult.wAgentCodeIn);
                            LoadAgentRemarkHis(AgentDtlResult.wAgentCodeIn);
                            LoadAgentJunket(AgentDtlResult.wAgentCodeIn);
                            LoadAgentJunketSales(AgentDtlResult.wAgentCodeIn);
                            LoadAgentCapital(AgentDtlResult.wAgentCodeIn);
                        }

                        // up level agent;
                        //GetMAgentByCodeInRt _rt2 = new GetMAgentByCodeInRt();
                        //AcsShared.SetBaseRt(_rt);
                        //_rt2.pAgentCodeIn = agentCodeIn;
                        if (!String.IsNullOrWhiteSpace(upLvlAgentCodeIn)) {
                            _rp = await _repository.GetAgent_ByKey(null, upLvlAgentCodeIn);

                            if (_rp != null && _rp.msg == "OK") {
                                UpLvAgent = _rp.wResult;

                                //OnViewModelInitDone();
                                //Messenger.Default.Send<string>("", "AgentDtl_ViewModel_Init_Done");
                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                            }
                        }

                        LoadUsrSMSGeoupSet(AgentDtlResult.wAgentCodeIn);
                        LoadUsrSMSTel_ByUser(AgentDtlResult.wAgentCodeIn);
                        LoadUsrSMSTel_ByAgentCodeIn(AgentDtlResult.wAgentCodeIn);
                        LoadCRMAgentSMSPreference(AgentDtlResult.wAgentCodeIn);
                        LoadAgentAccountTypeLst();

                        LoadLookup();
                        RaisePropertyChanged("btnGenWebPWContent");
                        RaisePropertyChanged("VisAgentJunket");

                        LoadAgentExt(AgentDtlResult.wAgentCodeIn);
                        LoadAgentAuthAccess(AgentDtlResult.wAgentCodeIn);
                        //if (AgentDtlResult.wType == "AUTH") {
                        //    GetAgentSunAppsAuth(AgentDtlResult.wAgentCodeIn);
                        //}
                        AgentDtlResult_ORG = (GetAgent_ByKeyResult)Share.Utils.CloneObject(AgentDtlResult);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAgentExt(string AgentCodeIn) {
            try {
                IsBusy = true;
                GetAgentExtByAgentCodeInRt _rt = new GetAgentExtByAgentCodeInRt() {
                    pAgentCodeIn = AgentCodeIn
                };
                GetAgentExtByAgentCodeInRp _rp = await _repository.GetAgentExtByAgentCodeInAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        AgentExtResult = _rp.wLst.FirstOrDefault();

                        AgentExtResult_ORG = (GetAgentExtByAgentCodeInResult)Share.Utils.CloneObject(_rp.wLst.FirstOrDefault());


                        LoadAgentRelateInfo(AgentExtResult.wAgentCodeIn_CompRelate);
                        LoadFollowByUsrName(AgentExtResult.wFollowByUsrID);

                        UcNationVM.LoadNationData(AgentNation, AgentExtResult.wProvinceCode, AgentExtResult.wCityCode, AgentExtResult.wCountyCode);

                        if (UcAgentReferrerCdVM != null) {
                            UcAgentReferrerCdVM.wReferrerProfileRID = AgentExtResult.wReferrerProfileRID;
                            wReferrerNoDisplay_ORG = UcAgentReferrerCdVM.wReferrerNo_DisPlay;
                            UcAgentReferrerCdVM.GetReferrerCommand.Execute(null);
                        }

                        _actionType = 'U';

                    } else {
                        AgentExtResult = new GetAgentExtByAgentCodeInResult {
                            wAgentCodeIn = _rt.pAgentCodeIn,
                            wMarketLevelType = "EMPTY",
                            wBindingSunAppTel = "",
                            wStoreOutOneTimeLimitAmt = Decimal.Zero,
                            wStoreOutPeriodLimitAmt = Decimal.Zero,
                            wAgentTypeRemark = "EMPTY",
                            wSunAppTransferLimit = 1000000,
                            wIsSunAppTransfer = "Y",
                            wIsCFTransfer = "N",
                            wAuRemark = 'N',
                            wIsSpecialCreateAcct = "N",
                            wIsSpecialCreateQualified = "I",
                            wReferrerProfileRID = 0
                        };

                        UcNationVM.LoadNationData(AgentNation, string.Empty, string.Empty, string.Empty);

                        _actionType = 'I';
                    }
                    Share.Utils.CopyClassProperties(AgentExtResult, ref __orgAgentExt);

                    SetAgentCreateState();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadAgentRelateInfo(string pAgentCodeIn_CompRelate) {
            if (pAgentCodeIn_CompRelate != string.Empty) {
                GetAgent_ByKeyRp _rp = await _repository.GetAgent_ByKey(Convert.ToInt64(pAgentCodeIn_CompRelate));
                if (_rp.wResult != null) {
                    AgentRelateDisplay = _rp.wResult.wAgentCode_Display;
                    VisAgentRelate = Visibility.Visible;
                }
            }
        }

        private void LoadAgentCapital(string wAgentCodeIn) {
            if (wAgentCodeIn != string.Empty) {
                GetAgentCapitalRp _rp = _repository.GetAgentCapital(new GetAgentCapitalRt {
                    pAgentCodeIn = wAgentCodeIn,
                    pCurrCode = "HKD"


                });
                if (_rp.wLst != null && _rp.wLst.Count() > 0 && _rp.wLst.Sum(r => r.wCapitalAmtRatedTo) > 0) {
                    IsShareAgent = true;
                } else {
                    IsShareAgent = false;
                }
            } else {
                IsShareAgent = false;
            }
        }

        private async void LoadAgentAuthAccess(string pAgentCodeIn) {
            try {
                IsBusy = true;
                GetAgentAuthAccessLstRt _rt = new GetAgentAuthAccessLstRt() {
                    pAgentCodeIn = pAgentCodeIn
                };
                GetAgentAuthAccessLstRp _rp = await _repository.GetAgentAuthAccessLstAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        List<GetAgentAuthAccessLstResult> _rtnLst = _rp.wLst.ToList();

                        foreach (GetAgentAuthAccessLstResult _temp in _rtnLst) {
                            if (_temp.wValue == 'Y') {
                                switch (_temp.wAuTypeCode) {
                                    case "AU_COMM":
                                        AgentAuthAccessResult.wAu_Comm = true;
                                        break;
                                    case "AU_STORE":
                                        AgentAuthAccessResult.wAu_Store = true;
                                        break;
                                    case "AU_IOU":
                                        AgentAuthAccessResult.wAu_IOU = true;
                                        break;
                                    case "AU_FREE_CAR":
                                        AgentAuthAccessResult.wAu_Free_Car = true;
                                        break;
                                    case "AU_CHARGED_CAR":
                                        AgentAuthAccessResult.wAu_Charged_Car = true;
                                        break;
                                    case "AU_PLACE_EXPENSE_CATE_F":
                                        AgentAuthAccessResult.wAu_Place_Expense_Cate_F = true;
                                        break;
                                    case "AU_SIGNTHE_BILL":
                                        AgentAuthAccessResult.wAu_Signthe_Bill = true;
                                        break;
                                    case "AU_ROOM":
                                        AgentAuthAccessResult.wAu_Room = true;
                                        break;
                                    case "AU_BOAT":
                                        AgentAuthAccessResult.wAu_Boat = true;
                                        break;
                                    case "AU_TICKET":
                                        AgentAuthAccessResult.wAu_Ticket = true;
                                        break;
                                    case "AU_FLIGHT":
                                        AgentAuthAccessResult.wAu_Flight = true;
                                        break;
                                    case "AU_SHOW_TICKET":
                                        AgentAuthAccessResult.wAu_Show_Ticket = true;
                                        break;
                                    case "AU_CHECKIN_BOOKING":
                                        AgentAuthAccessResult.wAu_Checkin_Booking = true;
                                        break;
                                    case "AU_PRIVATE_PLANE_BOOKING":
                                        AgentAuthAccessResult.wAu_Private_Plane_Booking = true;
                                        break;
                                    case "AU_VISA":
                                        AgentAuthAccessResult.wAu_Visa = true;
                                        break;
                                    case "AU_SHOPPING":
                                        AgentAuthAccessResult.wAu_Shopping = true;
                                        break;
                                    case "AU_YACHT":
                                        AgentAuthAccessResult.wAu_Yacht = true;
                                        break;
                                    case "AU_SUN_TRIP":
                                        AgentAuthAccessResult.wAu_Sun_Trip = true;
                                        break;

                                    case "AU_WALLET":
                                        AgentAuthAccessResult.wAu_Wallet = true;
                                        break;

                                    case "AU_CHECK_POINT":
                                        AgentAuthAccessResult.wAu_Check_Point = true;
                                        break;


                                }
                            }

                        }
                        AgentAuthAccessResult_ORG = (AgentAuthAccessModel)Share.Utils.CloneObject(AgentAuthAccessResult);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
                //2018-06-29 新授權SMS 原授權信息(未修改前)
                Share.Utils.CopyClassProperties(AgentAuthAccessResult, ref __orgAgentAuthAccess);

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void CheckAgentAppForm(string pAgentCodeIn) {
            if (string.IsNullOrEmpty(pAgentCodeIn)) {
                ChangePrintAccAppFormVisibility = Visibility.Collapsed;
                return;
            }

            try {
                CheckAgentAccAppFormVisibilityRp _agentExtRp = _repository.CheckAgentAccAppFormVisibility(new CheckAgentAccAppFormVisibilityRt() { pAgentCodeIn = pAgentCodeIn });
                if (_agentExtRp.wAccAppFormVisibility == "Y") {
                    ChangePrintAccAppFormVisibility = Visibility.Visible;
                } else {
                    ChangePrintAccAppFormVisibility = Visibility.Collapsed;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void CheckAgentQueForm(string pAgentCodeIn) {
            if (string.IsNullOrEmpty(pAgentCodeIn)) {
                ChangePrintAccQueFormVisibility = Visibility.Collapsed;
                return;
            }

            try {
                GetQuestByAgentCodeInRp _questRp = _repository.GetQuestByAgentCodeIn(new GetQuestByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn });
                if (_questRp.wLst.Count() > 0) {
                    ChangePrintAccQueFormVisibility = Visibility.Visible;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void CheckAgentIsCategoryInActiveWhiteList(string pAgentCodeIn) {
            __isCategoryInActiveWhiteList = false;
            if (string.IsNullOrEmpty(pAgentCodeIn)) {
                return;
            }

            try {
                CheckAgentIsCategoryInActiveWhiteListRp _checkRp = _repository.CheckAgentIsCategoryInActiveWhiteList(new CheckAgentIsCategoryInActiveWhiteListRt() { pAgentCodeIn = pAgentCodeIn });
                if (_checkRp.wLst.Count() > 0) {
                    __isCategoryInActiveWhiteList = true;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void SetControlState() {
            var param = ((EditAgentMessage)ParamIn);
            //if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_AGENT_SMS") == "Y") {
            //    SMSButtonVisibility = Visibility.Visible;
            //    Set_CommandEnable(CommandLst.SMSCommand, true);
            //    //AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoAgentAlertSMSRemark);
            //} else {
            //    Set_CommandEnable(CommandLst.SMSCommand, false);
            //    SMSButtonVisibility = Visibility.Collapsed;
            //}
            SmsTelSingleRoomVisibility = SysInfo.GetLoginInfoCtrlParam("HAS_SMS_SINGLE_ROOM") == "Y" ? Visibility.Visible : Visibility.Collapsed;
            IVRButtonsVisibility = SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_IVR", LoginInfo.wLineGrp) == "Y" ? Visibility.Visible : Visibility.Collapsed;

            if (param.Key == "NewAgent" || param.Key == "EditAgent" || param.Key == "NewUnderAgent") {
                MembershipVisibility = Visibility.Visible;
            }

            if (IsNew) {
                AgentNoEnabled = true;
                btnEditIOUContractNo_IsEnabled = true;
                btnEditCrContractNo_IsEnabled = true;
                AgentCodeOldVisibility = (__needGroupNo == "Y") ? Visibility.Visible : Visibility.Collapsed;
                UnderAgentAndAuthorizeButtonsVisibility = Visibility.Collapsed;
                IVRButtonsVisibility = Visibility.Collapsed;
                if (AgentDtlResult.wIsShareGrp == 'Y') {
                    GroupNoEnabled = true;
                    AgentCode_OldEnabled = true;
                    GroupNoVisibility = (__needGroupNo == "Y") ? Visibility.Visible : Visibility.Collapsed;
                    AgentNoVisibility = (__needGroupNo == "Y") ? Visibility.Collapsed : Visibility.Visible;
                    ShowAgentCodeVisibility = (__needGroupNo == "Y") ? Visibility.Visible : Visibility.Collapsed;
                } else {
                    GroupNoEnabled = false;
                    AgentCode_OldEnabled = false;
                    GroupNoVisibility = (AgentDtlResult.wGroupNo == "") ? Visibility.Collapsed : Visibility.Visible;
                    ShowAgentCodeVisibility = (AgentDtlResult.wGroupNo == "") ? Visibility.Collapsed : Visibility.Visible;
                }

                // V Line for New Format
                if (IsNewFormatAgentCodeLineGrpVList != null && AgentDtlResult.wLineGrp == "V" && AgentDtlResult.wType == "AGENT") {
                    GroupNoEnabled = (AgentDtlResult.wAgentLevel == 2) ? true : GroupNoEnabled;
                    GroupNoVisibility = (AgentDtlResult.wAgentLevel == 2) ? Visibility.Visible : GroupNoVisibility;
                    AgentCode_OldEnabled = true;
                    AgentNoVisibility = (AgentDtlResult.wAgentLevel == 2) ? Visibility.Visible : AgentNoVisibility;
                }
            } else {
                AgentNoEnabled = false;
                bool IsEnableContractNo = Check_RoleFunction("CONTRACTNO", FunctionCd);
                IOUContractNoCode_IsEnabled = IsEnableContractNo;
                btnEditIOUContractNo_IsEnabled = IsEnableContractNo;
                btnEditCrContractNo_IsEnabled = true;

                //if ((_agent.wType == "AGENT" || _agent.wType == "STORE" || _agent.wType == "STOREC") && !string.IsNullOrEmpty(_agent.wAgentCodeIn)) {
                //    LoadAgentHasTran(_agent.wAgentCodeIn);
                //    __isQLine = (_agent.wLineGrp == "Q") ? true : false;
                //    if (__isQLine) {
                //        CheckAgentTerminable(_agent.wAgentCodeIn);
                //    }
                //    if (ddsAgentRemarkHis.QueryParameters.Any()) ddsAgentRemarkHis.QueryParameters.Clear();
                //    ddsAgentRemarkHis.QueryParameters.Add(new Parameter() { ParameterName = "pAgentCodeIn", Value = _agent.wAgentCodeIn });
                //    ddsAgentRemarkHis.QueryParameters.Add(new Parameter() { ParameterName = "pUserRid", Value = AcsShared.LoginInfo.wUserRid ?? 0 });
                //    ddsAgentRemarkHis.QueryParameters.Add(new Parameter() { ParameterName = "pCompNo", Value = AcsShared.LoginInfo.wCompNo });
                //    ddsAgentRemarkHis.Load();
                //}

                if (IVRButtonsVisibility == Visibility.Visible) {
                    string[] _authIdentity = { "BOSS", "OWNER", "AUTH" };
                    IVRButtonsVisibility = (AgentDtlResult.wType == "AGENT" || (AgentDtlResult.wType == "AUTH" && _authIdentity.Contains(AgentDtlResult.wAuthIdentity))) ? Visibility.Visible : Visibility.Collapsed;
                    ChangeIVRPwdVisibility = string.IsNullOrEmpty(AgentDtlResult.wIVRPwd) ? Visibility.Collapsed : Visibility.Visible;
                }

                // Show Old Agent Code
                if ((AgentDtlResult.wAgentCode_Old ?? "") != AgentDtlResult.wAgentCode && !string.IsNullOrEmpty(AgentDtlResult.wAgentCode_Old)) {
                    AgentCodeOldVisibility = Visibility.Visible;
                }
                // hide tbGroupNo
                GroupNoVisibility = (AgentDtlResult.wGroupNo == "") ? Visibility.Collapsed : Visibility.Visible;
                ShowAgentCodeVisibility = (AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo == AgentDtlResult.wAgentCode) ? Visibility.Collapsed : Visibility.Visible;

                if (__sunCityline == "Y") {
                    ContractNoVisibility = Visibility.Visible;
                    CrContractNoVisibility = Visibility.Visible;
                    if (string.IsNullOrEmpty(AgentDtlResult.wIOUContractNo) == false || AgentDtlResult.wIOUContractNo != null)
                        EditIOUContractNoVisibility = Visibility.Collapsed;
                    else
                        EditIOUContractNoVisibility = Visibility.Visible;
                } else {
                    ContractNoVisibility = Visibility.Collapsed;
                    CrContractNoVisibility = Visibility.Collapsed;
                }
            }

            //2015-6-24
            //Bug:如果在DTL 版面 > 新增下線, 介紹人沒有清除,
            //Fix:moved from LoadAgent
            if (UcAgentCdVM1 != null) {
                UcAgentCdVM1.wAgentCodeIn = AgentDtlResult.wRelateAgentCodeIn;
                wRelateAgentCodeDisplay_ORG = UcAgentCdVM1.wAgentCode_DisPlay;
                UcAgentCdVM1.GetAgentCommand.Execute(null);
            }
            if (UcAgentCdVM2 != null) {
                UcAgentCdVM2.wAgentCodeIn = AgentDtlResult.wIntroducerCodeIn;
                wIntroducerCodeDisplay_ORG = UcAgentCdVM2.wAgentCode_DisPlay;
                UcAgentCdVM2.GetAgentCommand.Execute(null);
            }

            FormNumberVisibility = (AgentDtlResult.wFormNumber == null) ? Visibility.Collapsed : Visibility.Visible;

            HasRelation = !String.IsNullOrEmpty(AgentDtlResult.wRelation) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeName) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeDepartment);
            wRelation = HasRelation ? "T" : "F";

            if (AgentDtlResult.wType == "AUTH") {
                UnderAgentAndAuthorizeButtonsVisibility = Visibility.Collapsed;
                AgentNoEnabled = false;
                ContractNoVisibility = Visibility.Collapsed;
                CrContractNoVisibility = Visibility.Collapsed;
                AgentCodeOldVisibility = Visibility.Visible;
            } else if (AgentDtlResult.wType == "STORE") {
                UnderAgentAndAuthorizeButtonsVisibility = Visibility.Collapsed;
                ContractNoVisibility = Visibility.Collapsed;
                CrContractNoVisibility = Visibility.Collapsed;
            } else if (AgentDtlResult.wType == "AGENT") {
                ContractNoVisibility = Visibility.Visible;
                CrContractNoVisibility = Visibility.Visible;
                AgentCodeOldVisibility = Visibility.Visible;
            } else if (AgentDtlResult.wType == "AUTH") {
                UnderAgentAndAuthorizeButtonsVisibility = Visibility.Collapsed;
                ChangeIVRPwdVisibility = Visibility.Collapsed;

            }

            //bind to chkOverseasVIPExp.IsChecked
            ////if (_data.wOverseasVIPExp == "Y") {
            ////    tbOverseasVIPExpDtl.IsEnabled = true;
            ////}
            ////else {
            ////    tbOverseasVIPExpDtl.IsEnabled = false;
            ////    tbOverseasVIPExpDtl.Text = "";
            ////}

            // for Suncity Version and level 2 股東組
            if (LoginInfo.wRollVer == AcsRollVer.MVC_SUN01.ToString() && AgentDtlResult.wType == "AGENT" && AgentDtlResult.wIsShareGrp.Equals('Y')) {
                RelatedAgentVisibility = Visibility.Visible;
            } else {
                RelatedAgentVisibility = Visibility.Collapsed;
            }

            IsProvEnable = AgentDtlResult.wProvince == "CHN";
        }

        private void LoadLookup() {
            CompList = new ObservableCollection<UcCompanyModel>(SysInfo.UcCompany);
            CompList.Insert(0, new UcCompanyModel() {
                wCompNo = 0,
                wCName = Lang.txtSearchComboEmpty,
                wEName = Lang.txtSearchComboEmpty
            });

            ProvinceList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "PROVI" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo).ThenBy(q => q.wTitle));
            ProvinceList.Insert(0, new mLookupModel() { wType = "PROVI", wSeqNo = -1, wCode = "0", wTitle = "" });

            AgentTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "AGENTTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            //AgentTypeList.Insert(0, new mLookupModel() { wType = "AGENTTYPE", wSeqNo = -1, wCode = "", wTitle = "" });

            AgentLevelList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "AGENTLEVEL" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentLevelList.Insert(0, new mLookupModel() { wType = "AGENTLEVEL", wSeqNo = -1, wCode = "", wTitle = "" });

            AgentAcctTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_APPTYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentAcctTypeList.Insert(0, new mLookupModel() { wType = "ACCT_APPTYPE", wSeqNo = -1, wCode = "", wTitle = "" });

            AgentAppliedByList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_APPLIEDBY" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            AgentAppliedByList.Insert(0, new mLookupModel() { wType = "ACCT_APPLIEDBY", wSeqNo = -1, wCode = "", wTitle = "" });

            SpokenLangList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_SPOKEN" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            SpokenLangList.Insert(0, new mLookupModel() { wType = "ACCT_SPOKEN", wSeqNo = -1, wCode = "", wTitle = "" });

            WrittenLangList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_WRITTEN" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            WrittenLangList.Insert(0, new mLookupModel() { wType = "ACCT_WRITTEN", wSeqNo = -1, wCode = "", wTitle = "" });

            ContactMethodList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_COMMU" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            ContactMethodList.Insert(0, new mLookupModel() { wType = "ACCT_COMMU", wSeqNo = -1, wCode = "", wTitle = "" });

            OverseasFrequencyList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_OVERSEAS_F" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            OverseasFrequencyList.Insert(0, new mLookupModel() { wType = "ACCT_OVERSEAS_F", wSeqNo = -1, wCode = "", wTitle = "" });

            OtherCageTypeList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_VIP_TYPE" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            OtherCageTypeList.Insert(0, new mLookupModel() { wType = "ACCT_VIP_TYPE", wSeqNo = -1, wCode = "", wTitle = "" });

            //OverseasAreaList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ACCT_AREA" && x.wCode != "OTHERS" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            OverseasAreaList = new ObservableCollection<mLookupModel>();
            foreach (mLookupModel item in SysInfo.mLookup.Where(x => x.wType == "ACCT_AREA" && x.wCode != "OTHERS" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo).ToList()) {
                OverseasAreaList.Add((mLookupModel)Share.Utils.CloneObject(item));
            }

            SpecialCreateContentLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "SPECCRT_CONTENT" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));
            SpecialCreateContentLst.Insert(0, new mLookupModel() { wType = "SPECCRT_CONTENT", wSeqNo = -1, wCode = "", wTitle = "" });

            IsSpecialCreateQualifiedLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ISCRT_QUALIFIED" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo));

            SpecialCreateDeptLst = new ObservableCollection<DepartmentModel>(SysInfo.Department.Where(x => x.wCode == "DEVELOP" || x.wCode == "HOUSEKEEPER").OrderBy(q => q.wSeqNo));
            SpecialCreateDeptLst.Insert(0, new DepartmentModel() { wSeqNo = -1, wCode = "", wCName = "" });

            ProfessionList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ROLI_PROFESSION" && x.wLang == "CHN_T").OrderBy(q => q.wSeqNo));
            ProfessionList.Insert(0, new mLookupModel() { wType = "ROLI_PROFESSION", wSeqNo = -1, wCode = "", wTitle = "" });

            SourceOfFundList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ROLI_SOURCE_OF_FUND" && x.wLang == "CHN_T").OrderBy(q => q.wSeqNo));
            SourceOfFundList.Insert(0, new mLookupModel() { wType = "ROLI_SOURCE_OF_FUND", wSeqNo = -1, wCode = "", wTitle = "" });
            // IsNewFormatAgentCodeLineGrpVList = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "CHK_AGENTCODE" && x.wCode == "V"));

            List<string> _areasList = (AgentDtlResult.wOverseasArea ?? "").Split(',').ToList();
            foreach (mLookupModel _lu in OverseasAreaList) {
                _lu.wIsSelected = false;
            }

            foreach (string _a in _areasList) {
                foreach (mLookupModel _lu in OverseasAreaList) {
                    if (_a.Contains("OTHERS")) {
                        OverseasTimesOthers = _a.Replace("OTHERS|", "").Replace("|", "");
                    } else if (_lu.wCode == _a) {
                        _lu.wIsSelected = true;
                    }
                }
            }
        }

        private void LoadContractno(string pContractNo, string pCashContractNo) {
            try {
                int _2ndHypenPost = 0;
                string _2ndWord = "";

                if (!string.IsNullOrEmpty(AgentDtlResult.wIOUContractNo)) {
                    int _iouContractNoLength = AgentDtlResult.wIOUContractNo.Length;
                    int _1stHypenPost = AgentDtlResult.wIOUContractNo.IndexOf("-", System.StringComparison.Ordinal);
                    _2ndHypenPost = AgentDtlResult.wIOUContractNo.LastIndexOf("-", System.StringComparison.Ordinal);
                    string _1stWord = AgentDtlResult.wIOUContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));

                    if ((_2ndHypenPost + 1) <= _iouContractNoLength) {
                        _2ndWord = AgentDtlResult.wIOUContractNo.Substring((_2ndHypenPost + 1), (_iouContractNoLength - (_2ndHypenPost + 1)));
                        IOUContractNoSuffix_IsEnabled = true;
                    }

                    IOUContractNoCode = _1stWord;
                    IOUContractNoSuffix = _2ndWord;
                }

                string _cash2NdWord = "";

                if (!string.IsNullOrEmpty(AgentDtlResult.wCashIOUContractNo)) {
                    int _cashIouContractNoLength = AgentDtlResult.wCashIOUContractNo.Length;
                    int _cash1StHypenPost = AgentDtlResult.wCashIOUContractNo.IndexOf("-", System.StringComparison.Ordinal);
                    int _cash2NdHypenPost = AgentDtlResult.wCashIOUContractNo.LastIndexOf("-", System.StringComparison.Ordinal);
                    string _Cash1stWord = AgentDtlResult.wCashIOUContractNo.Substring((_cash1StHypenPost + 1), (_cash2NdHypenPost - (_cash1StHypenPost + 1)));

                    if ((_2ndHypenPost + 1) <= _cashIouContractNoLength) {
                        _cash2NdWord = AgentDtlResult.wCashIOUContractNo.Substring((_cash2NdHypenPost + 1), (_cashIouContractNoLength - (_cash2NdHypenPost + 1)));
                        CashIOUContractNoSuffix_IsEnabled = true;
                    }

                    CashIOUContractNoCode = _Cash1stWord;
                    CashIOUContractNoSuffix = _cash2NdWord;
                }

                if (!string.IsNullOrEmpty(AgentDtlResult.wLvl2CreditContractNo)) {
                    int _crContractNoLength = AgentDtlResult.wLvl2CreditContractNo.Length;
                    int _1stHypenPost = AgentDtlResult.wLvl2CreditContractNo.IndexOf("-", System.StringComparison.Ordinal);
                    _2ndHypenPost = AgentDtlResult.wLvl2CreditContractNo.LastIndexOf("-", System.StringComparison.Ordinal);
                    string _1stWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_1stHypenPost + 1), (_2ndHypenPost - (_1stHypenPost + 1)));

                    if ((_2ndHypenPost + 1) <= _crContractNoLength) {
                        _2ndWord = AgentDtlResult.wLvl2CreditContractNo.Substring((_2ndHypenPost + 1), (_crContractNoLength - (_2ndHypenPost + 1)));
                        CrContractNoSuffix_IsEnabled = true;
                    }

                    CrContractNoCode = _1stWord;
                    CrContractNoSuffix = _2ndWord;
                }

                if (AgentDtlResult.wIOUContractNo != null) {
                    IOUContractNoAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                }
                if (AgentDtlResult.wCashIOUContractNo != null) {
                    CashIOUContractNoAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                }
                if (AgentDtlResult.wLvl2CreditContractNo != null) {
                    CrContractNoAgentCode = AgentDtlResult.wGroupNo + AgentDtlResult.wAgentNo;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private async void LoadAgentLangLst() {
            try {
                GetAgentLangRp _rp = await _repository.GetAgentLang();
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        AgentLangList = new ObservableCollection<GetAgentLangResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private async void LoadAgentExists(string pType, string pValue, long pRowID) {
            try {
                var _rp = await _repository.GetAgentExists(pType, pValue, pRowID);
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        AgentExistsList = new ObservableCollection<GetAgentExistsResult>(_rp.wLst);

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }



        private void LoadCountryLst() {
            CountryList = new ObservableCollection<CountryCodeModel>(SysInfo.CountryCode);
        }

        private void LoadPlaceOfIssueLst() {
            List<PlaceOfIssueModel> _placeOfIssueLst = new List<PlaceOfIssueModel>();
            _placeOfIssueLst = (from record in SysInfo.CountryCode
                                select new PlaceOfIssueModel() {
                                    wCode = record.wCountryCode,
                                    wTitle = record.wCName
                                }).ToList();

            var _proviLst = SysInfo.mLookup.Where(x => x.wType == "PROVI" && x.wLang == SysInfo.LANGUAGE).OrderBy(q => q.wSeqNo).ThenBy(q => q.wTitle);
            _placeOfIssueLst.AddRange((from record in _proviLst
                                       select new PlaceOfIssueModel() {
                                           wCode = record.wCode,
                                           wTitle = record.wTitle
                                       }).ToList());

            PlaceOfIssueList = new ObservableCollection<PlaceOfIssueModel>(_placeOfIssueLst);
        }

        private async void CheckSameAgentCode(string pAgentCode, string pAgentCode_Old) {
            try {
                var _rp = await _repository.GetAgentSameCode(pAgentCode, pAgentCode_Old);

                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        var list = new ObservableCollection<GetAgentSameCodeResult>(_rp.wLst);

                        if ((list != null && list.Count > 0)) {
                            ShowMessage(DialogType.Caution, Lang.global_msgErrAgentCodeExists + " (" + AgentDtlResult.wAgentCode +
                                                                ((AgentDtlResult.wAgentCode_Old != "") ? ", " + AgentDtlResult.wAgentCode_Old : "") + ")");
                            if (__chkDuplicateType == "wAgentCode") {
                                if (AgentDtlResult.wIsShareGrp == 'Y' && __isNew) {//tbGroupNo.IsEnabled == true
                                    AgentDtlResult.wGroupNo = "";
                                } else {
                                    AgentDtlResult.wAgentNo = "";
                                }
                                AgentDtlResult.wAgentCode = "";
                                AgentDtlResult.wAgentCode_Old = "";
                            } else if (__chkDuplicateType == "wAgentCode_Old") {
                                AgentDtlResult.wAgentCode_Old = "";
                            }

                            //ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                            //PopErrorMessage = Lang.msgErrAgentCodeExists + " (" + pAgentCode +
                            //        ((pAgentCode_Old != "") ? ", " + pAgentCode_Old : "") + ")";
                        }
                        if (__Level_wo_ShareGrp > 9) {
                            ShowMessage(DialogType.Caution, Lang.txtMaxLevelHit);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }


        private async void LoadCRMAgentSMSPreference(string pAgentCodeIn) {
            GetCRMAgentSMSPreferenceRp _rp = await _repository.GetCRMAgentSMSPreferenceAsync(new GetCRMAgentSMSPreferenceRt() {
                pAgentCodeIn = pAgentCodeIn
            });

            if (_rp.msg == "OK") {
                if (_rp != null && _rp.wLst.Count() > 0) {
                    UcTelVM.SMSCRMData = new List<object>(new List<GetCRMAgentSMSPreferenceResult>());
                    UcTelVM.SMSEXPData = new List<object>(new List<GetCRMAgentSMSPreferenceResult>());
                    foreach (GetCRMAgentSMSPreferenceResult result in _rp.wLst) {
                        if (new[] { "SMS_CRM_INV_CUSTWINLOSS_OPEN", "SMS_CRM_INVENTORY_PURCHASE", "SMS_CRM_PURCHASE_REMINDER" }.Contains(result.wTemplateType)) {
                            UcTelVM.SMSEXPData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                            __SMSEXPData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                        } else {
                            UcTelVM.SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                            __SMSCRMData.Add(new GetCRMAgentSMSPreferenceResult() { wTemplateType = result.wTemplateType, wTemplateTypeName = Utils.GetLangByKey(result.wTemplateType), wStatus = result.wStatus, RecordState = result.RecordState, wUpdBy = result.wUpdBy, wUpdDt = result.wUpdDt });
                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }
        private async void SaveData() {

            if (AgentDtlResult.wAuthIdentity == "MDBOSS" && ((EditAgentMessage)ParamIn).pActionType == 'I') {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtMDBoss);
            }
            //    (LoginInfo.wDept == "DEVELOP" && AgentDtlResult.wAuthIdentity == "MDBOSS")) {
            else {

                if (__isNew) {
                    Cal_UsrSMSTel_ByUser();
                    Cal_UsrSMSTel_ByAgentCodeIn();
                    Cal_MTBUsrSMSTel_ByAgentCodeIn();
                    Fill_SMSTel();
                }

                // SaveCommand.RaiseCanExecuteChanged();
                var selectedAreas = OverseasAreaList.Where(x => x.wIsSelected == true);
                string _bindingSunAppTel = string.Empty;
                string _newProvince = string.Empty;
                string _newCity = string.Empty;
                string _newCounty = string.Empty;

                string _selectedAreas = string.Join(",", selectedAreas.Select(s => s.wCode));
                _selectedAreas += (!string.IsNullOrEmpty(OverseasTimesOthers)) ? ((!string.IsNullOrEmpty(_selectedAreas) ? "," : "") + "OTHERS|" + OverseasTimesOthers + "|") : "";

                AgentDtlResult.wRelateAgentCodeIn = UcAgentCdVM1.wAgentCodeIn;
                AgentDtlResult.wIntroducerCodeIn = UcAgentCdVM2.wAgentCodeIn;
                AgentDtlResult.wIntroducerCodeIn2 = UcAgentCdVM3.wAgentCodeIn;
                AgentExtResult.wReferrerProfileRID = UcAgentReferrerCdVM.wReferrerProfileRID;
                AgentDtlResult.wOverseasArea = _selectedAreas;
                AgentDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
                AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                AgentDtlResult.wAuthBy = base.UpdateAuthRid ?? 0;
                AgentDtlResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (!__isNew) { //Carey auth form popup agent dtl log
                    AgentDtlResult.wUpdBy = AgentDtlLogModel.pUpdBy;
                    AgentDtlResult.wAuthBy = AgentDtlLogModel.pAuthBy;
                }

                AgentDtlResult.wIsShareGrp = AgentDtlResult.wIsShareGrp == 'N' ? ' ' : AgentDtlResult.wIsShareGrp;
                if (UcNationVM.EnteredCountry != null) {
                    AgentDtlResult.wNationality = UcNationVM.EnteredCountry.wCountryCode ?? "";
                    AgentDtlResult.wNationalityDesc = UcNationVM.EnteredCountry.wCName ?? "";
                }

                //Web password encryption
                if (!__IsGenWebPassword && PageActionType == ActionType.INSERT) {
                    __wWebPassword = GenAgentWebPassword();
                    __IsGenWebPassword = true;
                }
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                if (__IsGenWebPassword) {
                    AgentDtlResult.wWebPassword = _symCrpt.Encrypt(__wWebPassword);
                    AgentDtlResult.wIsSysTelbPw = 'Y';
                }

                //2018-09-19 OP#21863,編輯戶口內聯絡資料設定,戶口狀態要為有效一定需要輸入電話和SMS電話
                //2018-08-30 OP#21575  查數易 > 修改戶口記錄內如果DEL 哂所有SMS電話號碼再儲存需要自動INACTIVE個戶口  -->OP#21863,編輯戶口內聯絡資料設定
                //if (AgentDtlResult.wType == "AGENT" && AgentDtlResult.wStatus == 'A' && (UcTelVM.TelData.Count() == 0 || UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count == 0)) {
                //    AgentDtlResult.wStatus = 'I';
                //}

                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                try {
                    List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = UsrSMSTel_ByUser.GetChange().ToList();
                    List<GetUsrSMSGroupSetResult> _usrSMSGroupChangeList = UsrSMSGroupSet.GetChange().ToList();

                    if (UcTelInputVM != null && UcTelInputVM.InputDataList != null) {
                        _usrSMSTelChangeList.AddRange(UsrSMSTel_ByAgentCodeIn.GetChange().Select(s => s.CastWithPropertyNames<GetUsrSMSTel_ByUserResult>()).ToList());

                        _usrSMSTelChangeList.AddRange(UsrMTBSMSTel_ByAgentCodeIn.GetChange().Select(s => s.CastWithPropertyNames<GetUsrSMSTel_ByUserResult>()).ToList());

                        if (_usrSMSTelChangeList.Where(x => x.RecordState.Equals("I") && x.wTel == null).Count() > 0) {
                            ShowMessage(DialogType.Warning, Lang.MsgSaveFailTel);
                            IsBusy = false;
                            return;
                        }
                        //this code will be used after data modification finished in LIVE -- 2016-11-14
                        //    string _telStr = "";
                        //    if (UcTelInputVM.InputDataList.Where(w => w.wSMSGrp == "TEL_GRP_TEL").Any())
                        //        _telStr = string.Join(", ", UcTelInputVM.InputDataList.Where(w => w.wSMSGrp == "TEL_GRP_TEL").Select(s => (s.wDialCode != null ? " + " : "") + (s.wDialCode ?? "") + (s.wDialCode != null ? "-" : "") + (s.wTel ?? "")).ToList());

                        //    AgentDtlResult.wTel = _telStr;

                        //    string _othersTelStr = "";
                        //    if (UcTelInputVM.InputDataList.Where(w => w.wSMSGrp == "TEL_GRP_OTHERS").Any())
                        //        _othersTelStr = string.Join(", ", UcTelInputVM.InputDataList.Where(w => w.wSMSGrp == "TEL_GRP_OTHERS").Select(s => (s.wDialCode != null ? " + " : "") + (s.wDialCode ?? "") + (s.wDialCode != null ? "-" : "") + (s.wTel ?? "")).ToList());

                        //    AgentDtlResult.wTelOther = _othersTelStr;
                    }


                    GetAgentAccountTypeTranV2LstResult _agentAccountType = new GetAgentAccountTypeTranV2LstResult {
                        RowID = 0,
                        wDate = DateTime.UtcNow.AddHours(8),
                        wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                        wAccountTypeFm = __wAccountType_Org == null ? string.Empty : __wAccountType_Org,
                        wAccountTypeTo = AgentDtlResult.wAccountType,
                        wUpdBy = (__isNew == false ? (AgentDtlLogModel.pUpdBy ?? 0) : (base.UpdateUserRid ?? 0)),
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wStatus = '-',
                        wNewStarCount = 0,
                        wPopStarCount = 0,
                        wStarCount = 0,
                        wKingCount = 0,
                        wRollingAmt = 0,
                        wIsManual = 'Y'
                    };
                    if (UsrSMSGroupSet.GetChange().ToList().Count() > 0) {
                        UsrSMSGroupSet.GetChange().ToList().ForEach(q => q.wUpdBy = base.UpdateUserRid ?? 0);
                        UsrSMSGroupSet.GetChange().ToList().ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                    }

                    if (_usrSMSTelChangeList.Count() > 0) {
                        _usrSMSTelChangeList.ForEach(q => q.wUpdBy = (!__isNew && AgentDtlLogModel != null) ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid);
                        _usrSMSTelChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                    }

                    if (_usrSMSGroupChangeList.Count() > 0) {
                        _usrSMSGroupChangeList.ForEach(q => q.wUpdBy = (!__isNew && AgentDtlLogModel != null) ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0);
                        _usrSMSGroupChangeList.ForEach(q => q.wUpdDt = DateTime.UtcNow.AddHours(8));
                    }

                    //如果敏感資料有修改, 需要審批
                    if ((__isSensitiveAltered || (AgentDtlResult.wType == "AUTH" && PageActionType == ActionType.INSERT)) && IsSendSMS) {
                        string _allAlteredStr = "";
                        string _allAlteredManageStr = "";
                        string _appliedReason = "";
                        GetAgent_ByKeyResult _newAgent = AgentDtlResult;
                        GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;

                        //Province, City, County Update Later
                        GenAccountInfoAllAlteredStr(_newAgent, _oldAgent, "", "", "", out _allAlteredStr, out _allAlteredManageStr, out _appliedReason);

                        //Agentext model
                        string _setAgentExtJson = GenSetAgentExtJson();
                        string _setAgentAuthAccessLstJson = "";
                        if (AgentDtlResult.wType == "AUTH") {
                            //AgentAuthAccess model
                            _setAgentAuthAccessLstJson = GenAgentAuthAccessLstJson();
                        }

                        var _rtn = await _repository.SetProcessAccountInfoApplication(new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                         //new List<GetUsrSMSTel_ByUserResult>(UsrSMSTel_ByUser.GetChange()),
                         _usrSMSTelChangeList,
                         new List<GetUsrSMSGroupSetResult>(UsrSMSGroupSet.GetChange()),
                         new List<GetAgentAccountTypeTranV2LstResult>() { _agentAccountType },
                         agentDtlTranLogDetailList,
                         ((EditAgentMessage)ParamIn).pActionType,
                         (AgentDtlResult.wType == "AUTH") ? AgentDtlResult.wUpLvlAgentCodeIn : AgentDtlResult.wAgentCodeIn,
                         AgentDtlResult.wAgentCodeIn ?? "",
                         _allAlteredStr, _allAlteredManageStr, _appliedReason,
                         _setAgentExtJson, _setAgentAuthAccessLstJson, __sensitiveDataChangedFieldStr,
                         (__isNew == false ? (AgentDtlLogModel.pUpdBy ?? 0) : (base.UpdateUserRid ?? 0)),
                         (__isNew == false ? (AgentDtlLogModel.pAuthBy ?? 0) : (base.UpdateAuthRid ?? 0))
                         );
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            Run_CloseCommand(PopupResultType.Success);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                        }
                    } else {
                        var _rtn = await _repository.SetAgent(
                             new List<GetAgent_ByKeyResult>() { AgentDtlResult },
                             //new List<GetUsrSMSTel_ByUserResult>(UsrSMSTel_ByUser.GetChange()),
                             _usrSMSTelChangeList,
                             new List<GetUsrSMSGroupSetResult>(UsrSMSGroupSet.GetChange()),
                             new List<GetAgentAccountTypeTranV2LstResult>() { _agentAccountType },
                             ((EditAgentMessage)ParamIn).pActionType,
                         agentDtlTranLogDetailList
                         );

                        if (_rtn.msg == "OK") {
                            //if (AgentDtlResult.wType == "AGENT") {
                            if (((EditAgentMessage)ParamIn).pActionType == 'I') {
                                AgentExtResult.wAgentCodeIn = _rtn.wResult.RowID.ToString();
                            }
                            if (UcNationVM.EnteredProvince != null) {
                                AgentExtResult.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode;

                                _rtn.wResult.wProvince = UcNationVM.EnteredProvince.wCountryCode;
                                _rtn.wResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName;
                                _newProvince = UcNationVM.EnteredProvince.wCountryCode;
                                //AgentExtResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName;
                            }
                            if (UcNationVM.EnteredCounty != null) {
                                AgentExtResult.wCountyCode = UcNationVM.EnteredCounty.wCountryCode;

                                _rtn.wResult.wCounty = UcNationVM.EnteredCounty.wCountryCode;
                                _rtn.wResult.wCountyDesc = UcNationVM.EnteredCounty.wCName;
                                _newCounty = UcNationVM.EnteredCounty.wCountryCode;

                                //AgentExtResult.wCountyDesc = UcNationVM.EnteredCounty.wCName;
                            }
                            if (UcNationVM.EnteredCity != null) {
                                AgentExtResult.wCityCode = UcNationVM.EnteredCity.wCountryCode;
                                //AgentExtResult.wCityDesc = UcNationVM.EnteredCity.wCName;

                                _rtn.wResult.wCity = UcNationVM.EnteredCity.wCountryCode;
                                _rtn.wResult.wCityDesc = UcNationVM.EnteredCity.wCName;
                                _newCity = UcNationVM.EnteredCity.wCountryCode;

                                // AgentExtResult.wCityDesc = UcNationVM.EnteredCity.wCName;
                            }

                            //Post Agent SunApps New Auth Right to WebAPI
                            //if (AgentDtlResult.wType == "AUTH") {
                            //    SetAgentAppsNewAuthAccess(((EditAgentMessage)ParamIn).pActionType == 'I' ? _rtn.wResult.RowID.ToString() : AgentDtlResult.wAgentCodeIn);
                            //}
                            // Update CRM SMS Template Setting
                            if (AgentDtlResult.wType == "AGENT") {
                                __SMSCRMData.ForEach(s => s.wAgentCodeIn = (((EditAgentMessage)ParamIn).pActionType == 'I' ? _rtn.wResult.RowID.ToString() : AgentDtlResult.wAgentCodeIn));
                                __SMSCRMData.ForEach(s => s.wUpdBy = !__isNew ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid);
                                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                                    if (__SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus != _rec.wStatus && _rec.RecordState != "I") {
                                        __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                        __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().RecordState = "U";
                                    } else if (_rec.RecordState == "I") {
                                        __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                        __SMSCRMData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wUpdDt = DateTime.UtcNow.AddHours(8); ;
                                    }
                                }

                                __SMSEXPData.ForEach(s => s.wAgentCodeIn = (((EditAgentMessage)ParamIn).pActionType == 'I' ? _rtn.wResult.RowID.ToString() : AgentDtlResult.wAgentCodeIn));
                                __SMSEXPData.ForEach(s => s.wUpdBy = !__isNew ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid);
                                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                                    if (__SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus != _rec.wStatus && _rec.RecordState != "I") {
                                        __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                        __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().RecordState = "U";
                                    } else if (_rec.RecordState == "I") {
                                        __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wStatus = _rec.wStatus;
                                        __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault().wUpdDt = DateTime.UtcNow.AddHours(8); ;
                                    }
                                }

                                var _rp = await _repository.SetCRMAgentSMSPreferenceAsync(new SetCRMAgentSMSPreferenceRt() { pData = (__SMSCRMData.Concat(__SMSEXPData)).ToArray() });
                                if (_rp.msg != "OK") {
                                    ShowMessage(DialogType.Error, Lang.txtSetCRMAgentSMSPreferenceFail + "\r\n" + _rp.msg);
                                } else {
                                    foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                                        _rec.RecordState = "N";
                                    }

                                    foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                                        _rec.RecordState = "N";
                                    }
                                }
                            }


                            List<GetAgentExtByAgentCodeInResult> _tempResult = new List<GetAgentExtByAgentCodeInResult>();
                            //New mAgentExt model
                            if (AgentExtResult == null) {
                                GetAgentExtByAgentCodeInRp _agentExtRp = _repository.GetAgentExtByAgentCodeIn(new GetAgentExtByAgentCodeInRt() { pAgentCodeIn = AgentDtlResult.wAgentCodeIn });
                                if (_agentExtRp.wLst.Count() > 0) {
                                    AgentExtResult = _agentExtRp.wLst.FirstOrDefault();
                                } else {
                                    AgentExtResult = new GetAgentExtByAgentCodeInResult {
                                        wAgentCodeIn = _rtn.wResult.RowID.ToString(),
                                        wMarketLevelType = "EMPTY",
                                        wBindingSunAppTel = "",
                                        wStoreOutOneTimeLimitAmt = Decimal.Zero,
                                        wStoreOutPeriodLimitAmt = Decimal.Zero,
                                        //wSunAppTransferLimit = 1000000,
                                        wAuRemark = 'N',
                                        wIsSpecialCreateAcct = "N",
                                        wIsSpecialCreateQualified = "I"
                                    };
                                }
                            }
                            _tempResult.Add(AgentExtResult);

                            if (_tempResult.Count > 0) {

                                SetGroupMarkerSetRt s = new SetGroupMarkerSetRt();
                                List<GetGroupMarkerSetResult> groupMarkerList = new List<GetGroupMarkerSetResult>();
                                foreach (var item in _tempResult) {
                                    item.wUpdBy = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0;
                                    item.wUpdDt = DateTime.UtcNow.AddHours(8);

                                    foreach (var _col in item.GetType().GetProperties()) {
                                        // Check char column and value is null, set default value for Transform XML
                                        if (_col.PropertyType.Equals(typeof(char)) &&
                                            _col.GetValue(item).Equals(char.MinValue)) {
                                            _col.SetValue(item, 'N');
                                        }
                                    }
                                    if (item.wIsExtGrp == 'Y') {
                                        var grt = await _repository.GetGroupMarkerSetAsync(new GetGroupMarkerSetRt() { pAgentCodeIn = item.wAgentCodeIn, pCageCodeIn = "", pCompNo = 0, pCurrCode = "" });
                                        if (grt.wRecordCount == 0) {
                                            groupMarkerList.Add(new GetGroupMarkerSetResult() {
                                                wAgentCode = AgentDtlResult.wAgentCode_Old,
                                                wAgentCodeIn = item.wAgentCodeIn,
                                                wCurDateTime = DateTime.UtcNow.AddHours(8),
                                                wCageCodeIn = "",
                                                LineGrp = LoginInfo.wLineGrp,
                                                RecordState = "I",
                                                wCurrCode = "",
                                                wStatus = 'A',
                                                wCompNo = 0,
                                                wProfitRate = 0,
                                                wUpdDt = DateTime.UtcNow.AddHours(8),
                                                wUpdby = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : UpdateUserRid ?? 0,
                                            });
                                        }
                                    }
                                }

                                s.pData = groupMarkerList.ToArray();
                                var _rp = _repository.SetGroupMarkerSet(s);

                                // #Save.Ext
                                SetAgentExtRt _rt = new SetAgentExtRt() {
                                    pData = _tempResult.ToArray(),
                                    bActionType = _actionType,
                                    bMainCompNo = LoginInfo.wCompMainNo,
                                    pTranLogDetail = agentExtTranLogDetailList.ToArray()
                                };
                                string _msg = await _repository.SetAgentExt(_rt);
                                if (_msg == "OK") {
                                    if (AgentDtlResult.wType == "AUTH") {
                                        //2018-06-11 OP#19652 授權人授權項目修改
                                        List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
                                        string _agentCodeIn = _rtn.wResult.RowID.ToString();
                                        long _updBy = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0;
                                        DateTime _updDt = DateTime.UtcNow.AddHours(8);
                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_COMM",
                                            wValue = AgentAuthAccessResult.wAu_Comm ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_STORE",
                                            wValue = AgentAuthAccessResult.wAu_Store ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_IOU",
                                            wValue = AgentAuthAccessResult.wAu_IOU ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_FREE_CAR",
                                            wValue = AgentAuthAccessResult.wAu_Free_Car ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_CHARGED_CAR",
                                            wValue = AgentAuthAccessResult.wAu_Charged_Car ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_PLACE_EXPENSE_CATE_F",
                                            wValue = AgentAuthAccessResult.wAu_Place_Expense_Cate_F ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_SIGNTHE_BILL",
                                            wValue = AgentAuthAccessResult.wAu_Signthe_Bill ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_ROOM",
                                            wValue = AgentAuthAccessResult.wAu_Room ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_BOAT",
                                            wValue = AgentAuthAccessResult.wAu_Boat ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_TICKET",
                                            wValue = AgentAuthAccessResult.wAu_Ticket ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_FLIGHT",
                                            wValue = AgentAuthAccessResult.wAu_Flight ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_SHOW_TICKET",
                                            wValue = AgentAuthAccessResult.wAu_Show_Ticket ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_CHECKIN_BOOKING",
                                            wValue = AgentAuthAccessResult.wAu_Checkin_Booking ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_PRIVATE_PLANE_BOOKING",
                                            wValue = AgentAuthAccessResult.wAu_Private_Plane_Booking ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_VISA",
                                            wValue = AgentAuthAccessResult.wAu_Visa ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_SHOPPING",
                                            wValue = AgentAuthAccessResult.wAu_Shopping ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_YACHT",
                                            wValue = AgentAuthAccessResult.wAu_Yacht ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_SUN_TRIP",
                                            wValue = AgentAuthAccessResult.wAu_Sun_Trip ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_WALLET",
                                            wValue = AgentAuthAccessResult.wAu_Wallet ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });

                                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                            wAgentCodeIn = _agentCodeIn,
                                            wAuTypeCode = "AU_CHECK_POINT",
                                            wValue = AgentAuthAccessResult.wAu_Check_Point ? 'Y' : 'N',
                                            wUpdBy = _updBy,
                                            wUpdDt = _updDt
                                        });
                                        SetAgentAuthAccessRt _tempRt = new SetAgentAuthAccessRt() { pData = _tempAgentAuthAccessLstResult.ToArray(), bMainCompNo = LoginInfo.wCompMainNo };
                                        SetBaseRp _tempRp = await _repository.SetAgentAuthAccess(_tempRt);
                                        if (_tempRp.msg == "OK") {
                                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                            base.Run_CloseCommand(PopupResultType.Success);
                                            Set_CommandEnable(CommandLst.SaveCommand, true);

                                        } else {
                                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _tempRp.msg);
                                        }
                                    } else {
                                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                        base.Run_CloseCommand(PopupResultType.Success);
                                        Set_CommandEnable(CommandLst.SaveCommand, true);
                                    }

                                } else {
                                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                                }


                            }
                            //}
                            else {
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                Set_CommandEnable(CommandLst.SaveCommand, true);
                            }
                            //var _result = true;
                            //// Add Photo
                            //if (_rtn.wResult != null) {
                            //    if (UcPhotoVM1.NewPhoto == true) {
                            //        _result &= UcPhotoVM1.SaveFile(_rtn.wResult.RowID.ToString(), base.UpdateUserRid);
                            //    }
                            //    if (UcPhotoVM2.NewPhoto == true) {
                            //        _result &= UcPhotoVM2.SaveFile(_rtn.wResult.RowID.ToString(), base.UpdateUserRid);
                            //    }
                            //    if (UcPhotoVM3.NewPhoto == true) {
                            //        _result &= UcPhotoVM3.SaveFile(_rtn.wResult.RowID.ToString(), base.UpdateUserRid);
                            //    }
                            //    if (UcPhotoVM4.NewPhoto == true) {
                            //        _result &= UcPhotoVM4.SaveFile(_rtn.wResult.RowID.ToString(), base.UpdateUserRid);
                            //    }
                            //    if (UcPhotoVM5.NewPhoto == true) {
                            //        _result &= UcPhotoVM5.SaveFile(_rtn.wResult.RowID.ToString(), base.UpdateUserRid);
                            //    }
                            //}

                            if (PageActionType == ActionType.INSERT && __agentType == "AGENT" && _rtn.wResult != null && AgentDtlResult.wAuthIdentity != "MDBOSS") {
                                AgentDtlResult.wAgentCodeIn = _rtn.wResult.wAgentCodeIn;

                                //if (SMSButtonVisibility == Visibility.Visible)
                                SendWelcomeSMS();

                                SendSMSToUpLvAgent();

                                SendSMSToLvl4To9();

                                //Insert new agent exclude V line and ZU Share Group Agent
                                SendAgentWebPasswordTelebet(AgentDtlResult.wLineGrp, AgentDtlResult.wShareGrp, false);
                                BaseSetSMS(smsModelList);

                                SendSpecialCreateSMS(); //2018-07-23 OP#20576,會計開戶條件，特批開戶

                                CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", "CREDITDTL_RTN",
                                    new ModelBase {
                                        bAgentCodeIn = _rtn.wResult.wAgentCodeIn,
                                        bActionType = ActionType.INSERT
                                    },
                                    true, ActionType.INSERT, true, false);

                                // Create BTM Card by API
                                // Check Enable/Diable
                                if (LoginInfo.wIsBTM_Api) {
                                    CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.NewMemberCardLstView", "MEMBERCARD_RTN",
                                       new PopupEmptyMemberCardListModel {
                                           bAgentCodeIn = _rtn.wResult.wAgentCodeIn,
                                           bActionType = ActionType.INSERT,
                                           bData = _rtn.wResult
                                       },
                                       true, ActionType.EDIT, true, false);
                                }
                            } else if ((PageActionType == ActionType.EDIT || PageActionType == ActionType.UPDATE) && _rtn.wResult != null && __orgAgent != null && LoginInfo.wLineGrp == "" && AgentDtlResult.wAuthIdentity != "MDBOSS") {
                                GetAgent_ByKeyResult _newAgent = _rtn.wResult;
                                GetAgent_ByKeyResult _oldAgent = __orgAgent as GetAgent_ByKeyResult;
                                string _contentChangeStr = "";
                                SexOptLst _sexOptLst = new SexOptLst();
                                AgentStatusLstAll _agentStatusLst = new AgentStatusLstAll();
                                string _fromValue, _toValue;

                                _contentChangeStr += Environment.NewLine;
                                if (_oldAgent.wCName != _newAgent.wCName) {
                                    _contentChangeStr += "<wtxtAgentCName> \r\n<wtxtFr> " + _oldAgent.wCName + " <wtxtChangeTo> " + _newAgent.wCName + Environment.NewLine;
                                }
                                if (_oldAgent.wEName != _newAgent.wEName) {
                                    _contentChangeStr += "<wtxtAgentEName> \r\n<wtxtFr> " + _oldAgent.wEName + " <wtxtChangeTo> " + _newAgent.wEName + Environment.NewLine;
                                }
                                if (_oldAgent.wNickName != _newAgent.wNickName) {
                                    _contentChangeStr += "<wtxtAgentNickName> \r\n<wtxtFr> " + _oldAgent.wNickName + " <wtxtChangeTo> " + _newAgent.wNickName + Environment.NewLine;
                                }
                                if (_oldAgent.wSex != _newAgent.wSex) {
                                    if (_oldAgent.wSex == 'M') {
                                        _contentChangeStr += "<wtxtAgentGender> \r\n<wtxtFr> " + "<wtxtAgentGender_M>" + " <wtxtChangeTo> " + "<wtxtAgentGender_F>" + Environment.NewLine;
                                    } else {
                                        _contentChangeStr += "<wtxtAgentGender> \r\n<wtxtFr> " + "<wtxtAgentGender_F>" + " <wtxtChangeTo> " + "<wtxtAgentGender_M>" + Environment.NewLine;
                                    }
                                }
                                if (_oldAgent.wBirthDate != _newAgent.wBirthDate) {
                                    _contentChangeStr += "<wtxtAgentBDay> \r\n<wtxtFr> " + (_oldAgent.wBirthDate != null ? ((DateTime)_oldAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + " <wtxtChangeTo> " + (_newAgent.wBirthDate != null ? ((DateTime)_newAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + Environment.NewLine;
                                }


                                SMSTelNoModel oldTelNoModel = new SMSTelNoModel();
                                SMSTelNoModel newTelNoModel = new SMSTelNoModel();

                                foreach (UcTelInputModel model in __IVRTelData) {
                                    if (model.TEL_GRP_TEL == 'A' || model.TEL_GRP_OTHERS == 'A') {
                                        oldTelNoModel.wIVRTel += (oldTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.TEL_GRP_APP == 'A') {
                                        oldTelNoModel.wAPPTel += (oldTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + model.wTel;
                                    }
                                }


                                foreach (SMSTelModel model in __TelData) {
                                    if (model.SMS_GRP_ACCOUNT == 'A') {
                                        oldTelNoModel.wTelSMS_Account += (oldTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;

                                    }
                                    if (model.SMS_GRP_AGENTUPD == 'A') {
                                        oldTelNoModel.wTelSMS_AGENTUPD += (oldTelNoModel.wTelSMS_AGENTUPD.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_IOU == 'A') {
                                        oldTelNoModel.wTelSMS_IOU += (oldTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_ROLLING == 'A') {
                                        oldTelNoModel.wTelSMS_ROLLING += (oldTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_COMMISSION == 'A') {
                                        oldTelNoModel.wTelSMS_COMMISSION += (oldTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_STORE == 'A') {
                                        oldTelNoModel.wTelSMS_STORE += (oldTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_MTHINT == 'A') {
                                        oldTelNoModel.wTelSMS_MTHINT += (oldTelNoModel.wTelSMS_MTHINT.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_BOOKING == 'A') {
                                        oldTelNoModel.wTelSMS_BOOKING += (oldTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_EXPENSE == 'A') {
                                        oldTelNoModel.wTelSMS_EXPENSE += (oldTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_TELEBET == 'A') {
                                        oldTelNoModel.wTelSMS_TELEBET += (oldTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_PROMO == 'A') {
                                        oldTelNoModel.wTelSMS_PROMO += (oldTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_OTHER == 'A') {
                                        oldTelNoModel.wTelSMS_OTHER += (oldTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }

                                }

                                foreach (UcTelInputModel model in UsrSMSTel_ByAgentCodeIn_Display) {
                                    if (model.TEL_GRP_TEL == 'A' || model.TEL_GRP_OTHERS == 'A') {
                                        newTelNoModel.wIVRTel += (newTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + model.wTel;
                                    }

                                    if (model.TEL_GRP_APP == 'A') {
                                        newTelNoModel.wAPPTel += (newTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + model.wTel;
                                    }
                                }

                                foreach (SMSTelModel model in UsrSMSTel_ByUser_Display) {
                                    if (model.SMS_GRP_ACCOUNT == 'A') {
                                        newTelNoModel.wTelSMS_Account += (newTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_AGENTUPD == 'A') {
                                        newTelNoModel.wTelSMS_AGENTUPD += (newTelNoModel.wTelSMS_AGENTUPD.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_IOU == 'A') {
                                        newTelNoModel.wTelSMS_IOU += (newTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_ROLLING == 'A') {
                                        newTelNoModel.wTelSMS_ROLLING += (newTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_COMMISSION == 'A') {
                                        newTelNoModel.wTelSMS_COMMISSION += (newTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_STORE == 'A') {
                                        newTelNoModel.wTelSMS_STORE += (newTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_MTHINT == 'A') {
                                        newTelNoModel.wTelSMS_MTHINT += (newTelNoModel.wTelSMS_MTHINT.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_BOOKING == 'A') {
                                        newTelNoModel.wTelSMS_BOOKING += (newTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_EXPENSE == 'A') {
                                        newTelNoModel.wTelSMS_EXPENSE += (newTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_TELEBET == 'A') {
                                        newTelNoModel.wTelSMS_TELEBET += (newTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_PROMO == 'A') {
                                        newTelNoModel.wTelSMS_PROMO += (newTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                    if (model.SMS_GRP_OTHER == 'A') {
                                        newTelNoModel.wTelSMS_OTHER += (newTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + model.wTel;
                                    }
                                }



                                if (CompareIsTelChange(_oldAgent.wTel, _newAgent.wTel)) {
                                    _contentChangeStr += "<wtxtAgentTel> \r\n<wtxtFr> " + _oldAgent.wTel + " <wtxtChangeTo> " + _newAgent.wTel + Environment.NewLine;
                                }
                                //if (CompareIsTelChange(_oldAgent.wTelSMS, _newAgent.wTelSMS)) {
                                //    _contentChangeStr += "<wtxtAgentTelSMS> \r\n<wtxtFr> " + _oldAgent.wTelSMS + " <wtxtChangeTo> " + _newAgent.wTelSMS + Environment.NewLine;
                                //}

                                if (CompareIsTelChange(oldTelNoModel.wIVRTel, newTelNoModel.wIVRTel)) {
                                    _contentChangeStr += "IVR電話 \r\n<wtxtFr> " + oldTelNoModel.wIVRTel + " <wtxtChangeTo> " + newTelNoModel.wIVRTel + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wAPPTel, newTelNoModel.wAPPTel)) {
                                    _contentChangeStr += "APP電話 \r\n<wtxtFr> " + oldTelNoModel.wAPPTel + " <wtxtChangeTo> " + newTelNoModel.wAPPTel + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_Account, newTelNoModel.wTelSMS_Account)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Account> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_Account + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_Account + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_AGENTUPD, newTelNoModel.wTelSMS_AGENTUPD)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_AgentUpd> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_AGENTUPD + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_AGENTUPD + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_IOU, newTelNoModel.wTelSMS_IOU)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_IOU> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_IOU + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_IOU + Environment.NewLine;
                                }
                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_ROLLING, newTelNoModel.wTelSMS_ROLLING)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Roll> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_ROLLING + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_ROLLING + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_COMMISSION, newTelNoModel.wTelSMS_COMMISSION)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Commission> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_COMMISSION + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_COMMISSION + Environment.NewLine;
                                }
                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_STORE, newTelNoModel.wTelSMS_STORE)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Store> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_STORE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_STORE + Environment.NewLine;
                                }

                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_EXPENSE, newTelNoModel.wTelSMS_EXPENSE)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Exp> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_EXPENSE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_EXPENSE + Environment.NewLine;
                                }

                                //if (CompareIsTelChange(oldTelNoModel.wTelSMS_TELEBET, newTelNoModel.wTelSMS_TELEBET)) {
                                //    _contentChangeStr += "<wtxtAgentTelSMS_Telebet> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_TELEBET + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_TELEBET + Environment.NewLine;
                                //}
                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_PROMO, newTelNoModel.wTelSMS_PROMO)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Promo> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_PROMO + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_PROMO + Environment.NewLine;
                                }
                                if (CompareIsTelChange(oldTelNoModel.wTelSMS_OTHER, newTelNoModel.wTelSMS_OTHER)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Other> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_OTHER + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_OTHER + Environment.NewLine;
                                }


                                /*

                                if (CompareIsTelChange(_oldAgent.wTelSMS_IOU, _newAgent.wTelSMS_IOU)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_IOU> \r\n<wtxtFr> " + _oldAgent.wTelSMS_IOU + " <wtxtChangeTo> " + _newAgent.wTelSMS_IOU + Environment.NewLine;
                                }
                                if (CompareIsTelChange(_oldAgent.wTelSMS_Roll, _newAgent.wTelSMS_Roll)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Roll> \r\n<wtxtFr> " + _oldAgent.wTelSMS_Roll + " <wtxtChangeTo> " + _newAgent.wTelSMS_Roll + Environment.NewLine;
                                }
                                if (CompareIsTelChange(_oldAgent.wTelSMS_Exp, _newAgent.wTelSMS_Exp)) {
                                    _contentChangeStr += "<wtxtAgentTelSMS_Exp> \r\n<wtxtFr> " + _oldAgent.wTelSMS_Exp + " <wtxtChangeTo> " + _newAgent.wTelSMS_Exp + Environment.NewLine;
                                }

                                */


                                if (_oldAgent.wIntroducerStaff != _newAgent.wIntroducerStaff) {
                                    _contentChangeStr += "<wtxtAgentIntroducerStaff> \r\n<wtxtFr> " + _oldAgent.wIntroducerStaff + " <wtxtChangeTo> " + _newAgent.wIntroducerStaff + Environment.NewLine;
                                }
                                if (_oldAgent.wIDNo != _newAgent.wIDNo) {
                                    _contentChangeStr += "<wtxtAgentID>\r\n<wtxtFr> <wtxtAgent_" + _oldAgent.wIDType + "> " + _oldAgent.wIDNo + " <wtxtChangeTo> <wtxtAgent_" + _newAgent.wIDType + "> " + _newAgent.wIDNo + Environment.NewLine;
                                }
                                if (_oldAgent.wNationality != _newAgent.wNationality) {
                                    _fromValue = _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).FirstOrDefault().wCName : "";
                                    _toValue = _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).FirstOrDefault().wCName : "";
                                    _contentChangeStr += "<wtxtAgentNationality> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                                }
                                if ((AgentExtResult_ORG.wProvinceCode == null ? "" : AgentExtResult_ORG.wProvinceCode) != (_newProvince == null ? "" : _newProvince)) {
                                    //_fromValue = ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).FirstOrDefault().wTitle : "";
                                    //_toValue = ProvinceList.Where(q => q.wCode == _newAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _newAgent.wProvince).FirstOrDefault().wTitle : "";
                                    _fromValue = AgentExtResult_ORG.wProvinceDesc;
                                    _toValue = _newAgent.wProvinceDesc;
                                    _contentChangeStr += "<wtxtAgentProvince> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                                }
                                if ((AgentExtResult_ORG.wCityCode == null ? "" : AgentExtResult_ORG.wCityCode) != (_newCity == null ? "" : _newCity)) {
                                    _fromValue = AgentExtResult_ORG.wCityDesc;
                                    _toValue = _newAgent.wCityDesc;

                                    //_contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _oldAgent.wCity + " <wtxtChangeTo> " + _newAgent.wCity + Environment.NewLine;
                                    _contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                                }

                                if ((AgentExtResult_ORG.wCountyCode == null ? "" : AgentExtResult_ORG.wCountyCode) != (_newCounty == null ? "" : _newCounty)) {
                                    _fromValue = AgentExtResult_ORG.wCountyDesc;
                                    _toValue = _newAgent.wCountyDesc;

                                    //_contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _oldAgent.wCity + " <wtxtChangeTo> " + _newAgent.wCity + Environment.NewLine;
                                    _contentChangeStr += "<wtxtAgentCounty> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                                }

                                if (_oldAgent.wLang1 != _newAgent.wLang1) {
                                    _contentChangeStr += "<wtxtAgentLang1> \r\n<wtxtFr> " + "<wtxtAgentLang_" + _oldAgent.wLang1 + ">" + " <wtxtChangeTo> " + "<wtxtAgentLang_" + _newAgent.wLang1 + ">" + Environment.NewLine;
                                }
                                //文字訊息
                                if (_oldAgent.wWrittenLang != _newAgent.wWrittenLang) {
                                    _contentChangeStr += "<wtxtAgentWrittenLang> \r\n<wtxtFr> " + "<wtxtWrittenLang_" + _oldAgent.wWrittenLang + ">" + " <wtxtChangeTo> " + "<wtxtWrittenLang_" + _newAgent.wWrittenLang + ">" + Environment.NewLine;
                                }
                                //聯絡方式
                                if (_oldAgent.wContactMethod != _newAgent.wContactMethod) {
                                    _contentChangeStr += "<wtxtAgentContactMethod> \r\n<wtxtFr> " + "<wtxtwContactMethod_" + _oldAgent.wContactMethod + ">" + " <wtxtChangeTo> " + "<wtxtwContactMethod_" + _newAgent.wContactMethod + ">" + Environment.NewLine;
                                }
                                //授權身份
                                if (_oldAgent.wAuthIdentity != _newAgent.wAuthIdentity) {
                                    _contentChangeStr += "<wtxtAuthIdentity> \r\n<wtxtFr> " + "<wtxtAuthIdentity_" + _oldAgent.wAuthIdentity + ">" + " <wtxtChangeTo> " + "<wtxtAuthIdentity_" + _newAgent.wAuthIdentity + ">" + Environment.NewLine;
                                }
                                string _contentChangeStr_Manage = "";
                                _contentChangeStr_Manage += Environment.NewLine;
                                if (_oldAgent.wStatus != _newAgent.wStatus) {
                                    string _statusStr = "<wtxtAgentStatus>"; // (__orgAgent.wType == "AGENT") ? "<wtxtAgentStatus>" : "<wtxtAuthoriserStatus>";
                                    _fromValue = _agentStatusLst.Where(q => q.Key == _oldAgent.wStatus.ToString()).Any() ? _agentStatusLst.Where(q => q.Key == _oldAgent.wStatus.ToString()).FirstOrDefault().Title : "";
                                    _toValue = _agentStatusLst.Where(q => q.Key == _newAgent.wStatus.ToString()).Any() ? _agentStatusLst.Where(q => q.Key == _newAgent.wStatus.ToString()).FirstOrDefault().Title : "";
                                    _contentChangeStr_Manage += _statusStr + " \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                                }

                                if (_newAgent.wType == "AUTH") {
                                    //2018-06-29 授權新修改SMS模板
                                    //賬房授權
                                    string _oldAccountAuthAction = "";
                                    string _newAccountAuthAction = "";

                                    //消費授權
                                    string _oldExpAuthAction = "";
                                    string _newExpAuthAction = "";

                                    // _oldAuthAction += _oldAgent.wau_ == 'Y' ? "<wtxtAuComm> " : "";
                                    //賬房授權
                                    _oldAccountAuthAction += __orgAgentAuthAccess.wAu_Comm ? "<wtxtAu_Comm>、" : "";
                                    _oldAccountAuthAction += __orgAgentAuthAccess.wAu_Store ? "<wtxtAu_Store>、" : "";
                                    _oldAccountAuthAction += __orgAgentAuthAccess.wAu_IOU ? "<wtxtAu_IOU>、" : "";
                                    _oldAccountAuthAction += _oldAgent.wAuOther == 'Y' ? ("<wtxtAu_Other>-" + _oldAgent.wAuOtherRemark + "、") : "";

                                    _newAccountAuthAction += AgentAuthAccessResult.wAu_Comm ? "<wtxtAu_Comm>、" : "";
                                    _newAccountAuthAction += AgentAuthAccessResult.wAu_Store ? "<wtxtAu_Store>、" : "";
                                    _newAccountAuthAction += AgentAuthAccessResult.wAu_IOU ? "<wtxtAu_IOU>、" : "";
                                    _newAccountAuthAction += _newAgent.wAuOther == 'Y' ? ("<wtxtAu_Other>-" + _newAgent.wAuOtherRemark + "、") : "";

                                    //消費
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Room ? "<wtxtAu_Room>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Free_Car ? "<wtxtAu_Free_Car>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Charged_Car ? "<wtxtAu_Charged_Car>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Place_Expense_Cate_F ? "<wtxtAu_Place_Expense_Cate_F>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Signthe_Bill ? "<wtxtAu_Signthe_Bill>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Boat ? "<wtxtAu_Boat>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Show_Ticket ? "<wtxtAu_Show_Ticket>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Ticket ? "<wtxtAu_Ticket>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Flight ? "<wtxtAu_Flight>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Private_Plane_Booking ? "<wtxtAu_Private_Plane_Booking>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Checkin_Booking ? "<wtxtAu_Checkin_Booking>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Visa ? "<wtxtAu_Visa>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Shopping ? "<wtxtAu_Shopping>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Yacht ? "<wtxtAu_Yacht>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Sun_Trip ? "<wtxtAu_Sun_Trip>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Wallet ? "<wtxtAu_Wallet>、" : "";
                                    _oldExpAuthAction += __orgAgentAuthAccess.wAu_Check_Point ? "<txtAu_Check_Point>、" : "";
                                    _oldExpAuthAction += __orgAgentExt.wAuRemark == 'Y' ? ("<wtxtAu_Remark>-" + __orgAgentExt.wAuRemarkValue + "、") : "";

                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Room ? "<wtxtAu_Room>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Free_Car ? "<wtxtAu_Free_Car>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Charged_Car ? "<wtxtAu_Charged_Car>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Place_Expense_Cate_F ? "<wtxtAu_Place_Expense_Cate_F>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Signthe_Bill ? "<wtxtAu_Signthe_Bill>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Boat ? "<wtxtAu_Boat>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Show_Ticket ? "<wtxtAu_Show_Ticket>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Ticket ? "<wtxtAu_Ticket>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Flight ? "<wtxtAu_Flight>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Private_Plane_Booking ? "<wtxtAu_Private_Plane_Booking>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Checkin_Booking ? "<wtxtAu_Checkin_Booking>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Visa ? "<wtxtAu_Visa>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Shopping ? "<wtxtAu_Shopping>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Yacht ? "<wtxtAu_Yacht>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Sun_Trip ? "<wtxtAu_Sun_Trip>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Wallet ? "<wtxtAu_Wallet>、" : "";
                                    _newExpAuthAction += AgentAuthAccessResult.wAu_Check_Point ? "<txtAu_Check_Point>、" : "";
                                    _newExpAuthAction += AgentExtResult.wAuRemark == 'Y' ? ("<wtxtAu_Remark>-" + AgentExtResult.wAuRemarkValue + "、") : "";


                                    /*
                                    賬房授權   wtxtCageAuth
                                    消費授權   wtxtExpAuth 
                                     */
                                    if (_oldAccountAuthAction != _newAccountAuthAction || _oldExpAuthAction != _newExpAuthAction) {
                                        string _authActionStr = "<wtxtAuthAction>\r\n";
                                        _contentChangeStr += _authActionStr;
                                        if (_oldAccountAuthAction != _newAccountAuthAction) {
                                            _contentChangeStr += "<wtxtCageAuth> <wtxtFr>" + ReplaceLastLetter(_oldAccountAuthAction, "、", "。") + " <wtxtChangeTo> " + ReplaceLastLetter(_newAccountAuthAction, "、", "。");
                                        }
                                        if (_oldExpAuthAction != _newExpAuthAction) {
                                            _contentChangeStr += "<wtxtExpAuth> <wtxtFr>" + ReplaceLastLetter(_oldExpAuthAction, "、", "。") + " <wtxtChangeTo> " + ReplaceLastLetter(_newExpAuthAction, "、", "。");

                                        }
                                        _contentChangeStr += Environment.NewLine;
                                    }
                                }


                                /*
                                 授權有更改, 所以修改SMS的模板2018-06-29
                                if (_newAgent.wType == "AUTH") {
                                    _oldAuthAction += _oldAgent.wAuComm == 'Y' ? "<wtxtAuComm> " : "";
                                    _oldAuthAction += _oldAgent.wAuExp == 'Y' ? "<wtxtAuExp> " : "";
                                    _oldAuthAction += _oldAgent.wAuIOU == 'Y' ? "<wtxtAuIOU> " : "";
                                    _oldAuthAction += _oldAgent.wAuTicket == 'Y' ? "<wtxtAuTicket> " : "";
                                    _oldAuthAction += _oldAgent.wAuRoom == 'Y' ? "<wtxtAuRoom> " : "";
                                    _oldAuthAction += _oldAgent.wAuStore == 'Y' ? "<wtxtAuStore> " : "";
                                    _oldAuthAction += _oldAgent.wAuShopping == 'Y' ? "<wtxtAuShopping> " : "";
                                    _oldAuthAction += _oldAgent.wAuOther == 'Y' ? ("<wtxtAuOther> " + _oldAgent.wAuOtherRemark) : "";

                                    _newAuthAction += _newAgent.wAuComm == 'Y' ? "<wtxtAuComm> " : "";
                                    _newAuthAction += _newAgent.wAuExp == 'Y' ? "<wtxtAuExp> " : "";
                                    _newAuthAction += _newAgent.wAuIOU == 'Y' ? "<wtxtAuIOU> " : "";
                                    _newAuthAction += _newAgent.wAuTicket == 'Y' ? "<wtxtAuTicket> " : "";
                                    _newAuthAction += _newAgent.wAuRoom == 'Y' ? "<wtxtAuRoom> " : "";
                                    _newAuthAction += _newAgent.wAuStore == 'Y' ? "<wtxtAuStore> " : "";
                                    _newAuthAction += _newAgent.wAuShopping == 'Y' ? "<wtxtAuShopping> " : "";
                                    _newAuthAction += _newAgent.wAuOther == 'Y' ? ("<wtxtAuOther> " + _newAgent.wAuOtherRemark) : "";
                                    if (_oldAuthAction != _newAuthAction) {
                                        string _authActionStr = "<wtxtAuthAction>";
                                        _contentChangeStr += _authActionStr + " \r\n<wtxtFr> " + _oldAuthAction + " <wtxtChangeTo> " + _newAuthAction + Environment.NewLine;
                                    }
                                }
                                */

                                // remark this and send using sp
                                ///*
                                if (_oldAgent.wStoreNegativeAmt != _newAgent.wStoreNegativeAmt) {
                                    //可負數卡Send Email
                                    SetNegativeStoreSendEmailRt _rt = new SetNegativeStoreSendEmailRt {
                                        wStoreNegativeAmt_Orign = _oldAgent.wStoreNegative == 'N' ? 0 : _oldAgent.wStoreNegativeAmt ?? 0,
                                        wStoreNegativeAmt = _newAgent.wStoreNegative == 'N' ? 0 : _newAgent.wStoreNegativeAmt ?? 0,
                                        pAgentCode_Display = _newAgent.wAgentCode_Display,
                                        pCName = _newAgent.wCName,
                                        pUpdBy = __isNew == false ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid,
                                        pAuthoize = __isNew == false ? AgentDtlLogModel.pAuthBy : base.UpdateAuthRid,
                                    };
                                    string msg = await _repository.SetNegativeStoreSendEmail(_rt);
                                    if (msg != "OK") {
                                        ShowMessage(DialogType.Error, Lang.txtSendEmaiFail + "\r\n" + msg);
                                    }
                                }
                                //*/

                                if (!string.IsNullOrEmpty(_contentChangeStr)) {
                                    _contentChangeStr = _contentChangeStr.Substring(0, _contentChangeStr.Length - 2);
                                }
                                if (!string.IsNullOrEmpty(_contentChangeStr) && IsSendSMS == true) {
                                    _contentChangeStr += _contentChangeStr_Manage;
                                    List<object> _smsResultList = new List<object>();
                                    if (smsModelList == null)
                                        smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTUPD;
                                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                    _smsModel.ActionType = 'I';

                                    Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                    _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                                    _smsTmp.wAgentCName = AgentDtlResult.wCName;
                                    _smsTmp.wAgentEName = AgentDtlResult.wEName;
                                    _smsTmp.wType = AgentDtlResult.wType;
                                    _smsTmp.wChangedContent = _contentChangeStr;
                                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                                    _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                    _smsModel.pAgnetUpdateModel = _smsTmp;
                                    _smsModel.pUpdBy = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0;

                                    _smsModel.pOrgSMSTel = new List<string>();
                                    _smsModel.pOrgSMSTel = OrgUsrSMSTel_ByUser.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT").Select(s => "+" + s.wDialCode + "-" + s.wTel).ToList();

                                    smsModelList.Add(_smsModel);
                                }
                                if (!string.IsNullOrEmpty(_contentChangeStr_Manage)) {
                                    _contentChangeStr_Manage = _contentChangeStr_Manage.Substring(0, _contentChangeStr_Manage.Length - 2);
                                }
                                if (!string.IsNullOrEmpty(_contentChangeStr_Manage) && IsSendSMS == true) {
                                    List<object> _smsResultList = new List<object>();
                                    if (smsModelList == null)
                                        smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTUPD_MANAGE;
                                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                    _smsModel.ActionType = 'I';

                                    Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                    _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                                    _smsTmp.wAgentCName = AgentDtlResult.wCName;
                                    _smsTmp.wAgentEName = AgentDtlResult.wEName;
                                    _smsTmp.wType = AgentDtlResult.wType;
                                    _smsTmp.wChangedContent = _contentChangeStr_Manage;
                                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                                    _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                    _smsModel.pAgnetUpdateModel = _smsTmp;
                                    _smsModel.pUpdBy = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0;

                                    //_smsModel.pOrgSMSTel = new List<string>();
                                    //_smsModel.pOrgSMSTel = OrgUsrSMSTel_ByUser.Where(m => m.wSMSGrp == "SMS_GRP_ACCOUNT").Select(s => "+" + s.wDialCode + "-" + s.wTel).ToList();

                                    smsModelList.Add(_smsModel);
                                }
                                //可負數帳戶監控 SMS
                                if ((_oldAgent.wStoreNegative != _newAgent.wStoreNegative || (_newAgent.wStoreNegative == 'Y' && _oldAgent.wStoreNegativeAmt != _newAgent.wStoreNegativeAmt))
                                    && IsSendSMS == true) {
                                    List<object> _smsResultList = new List<object>();
                                    if (smsModelList == null)
                                        smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                                    _smsModel.SMSType = SMSTemplateType.SMS_STORE_NEGATIVE;
                                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                    _smsModel.ActionType = 'I';

                                    Share.Models.SMS.SMSAgentUpdateModel _smsTmp = new Share.Models.SMS.SMSAgentUpdateModel();
                                    _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                                    _smsTmp.wAgentCName = AgentDtlResult.wCName;
                                    _smsTmp.wAgentEName = AgentDtlResult.wEName;
                                    _smsTmp.wType = AgentDtlResult.wType;
                                    _smsTmp.wPrevStoreNegativeAmt = _oldAgent.wStoreNegative == 'N' ? 0 : _oldAgent.wStoreNegativeAmt ?? 0;
                                    _smsTmp.wNewStoreNegativeAmt = _newAgent.wStoreNegative == 'N' ? 0 : _newAgent.wStoreNegativeAmt ?? 0;
                                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                                    _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                                    _smsModel.pAgnetUpdateModel = _smsTmp;
                                    _smsModel.pUpdBy = !__isNew ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                                    smsModelList.Add(_smsModel);
                                }

                                SendSMSAgentType(_oldAgent, _newAgent);

                                // 戶口跟進人變動
                                //if (__orgStatus != AgentDtlResult.wStatus) {
                                //    string _agentFollow = "";
                                //    string _type = "";
                                //    Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();
                                //    //List<SMSAgentFollowUpdModel> _smsfollowUpdLst = new List<SMSAgentFollowUpdModel>();

                                //    GetSMSAgentFollowRp rp = await _repository.GetSMSAgentFollowAsync(new GetSMSAgentFollowRt() {
                                //        pSmsType = "SMS_AGENT_FOLLOW_UPD",
                                //        pReferRid = 0,
                                //        pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                                //        pDepartment = "DEVELOP",
                                //        pIsMainInCharge = "N"
                                //    });

                                //    if (rp.msg == "OK") {
                                //        foreach (var s in rp.wLst) {
                                //            if (!_ADAccounts.ContainsKey(s.wUsrRid)) {
                                //                _agentFollow += "<wtxtMDFollow>：" + s.wTeamName + "-" + s.wCName + Environment.NewLine;
                                //                _ADAccounts.Add(s.wUsrRid, s.wADAccount ?? "");
                                //            }

                                //        }

                                //        // 2020-11-02 OP#39785 戶口歸屬變動SMS
                                //        if (__orgStatus == 'I' && AgentDtlResult.wStatus == 'A') { // 不活躍復甦
                                //            _type = Lang.txtSMSAGENTFOLLOWUPD_ACT;
                                //            SendIntroduceFollowStaffSMS(AgentDtlResult.wAgentCodeIn);//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                                //        } else if (__orgStatus == 'A' && AgentDtlResult.wStatus == 'I') { // 剔除
                                //            _type = Lang.txtSMSAGENTFOLLOWUPD_DEL;
                                //        }

                                //        var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                                //            wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                                //            wType = _type,
                                //            wContent = string.Empty,
                                //            wAgentFollow = _agentFollow,
                                //            wADAccounts = _ADAccounts
                                //        };

                                //        //_smsfollowUpdLst.Add(_smsfollowUpd);
                                //        if (_ADAccounts.Count > 0) {
                                //            SendAgentFollowUpdSMS(_smsfollowUpd);
                                //        }
                                //    }
                                //}


                                //2018-08-30 OP#21575  SMS 3. 如(1) / (2) 儲存時經手人和二次授權人都會收到SunPeople 發出訊息 (使用audit.sunpeople發送)
                                /*
                                 1.新增 -->I/A      不需要發SMS, 需要有一個SMS電話號
                                2.編輯I/A -->T    不需要發SMS, 冇CHECKING
                                3.編輯T --> I/A    需要發SMS, 需要有一個SMS電話號 -->不需要發，因為wStatus = 'T'的本身就不會進來
                                4.編輯A-- > I   沒有SMS電話號, 才需要發SMS, 否則不發 
                                5.編輯I-->A   需要有一個SMS電話號, 需要發SMS, 否則不能SAVE
                                6.編輯A  本身沒有電話, 需要轉成I, 發SMS -->OP#21863,編輯戶口內聯絡資料設定,不能SAVE,所以也不會發
                                 */
                                if (AgentDtlResult.wType == "AGENT" && __orgStatus != AgentDtlResult.wStatus) {
                                    //  3.編輯T --> I/A    需要發SMS, 需要有一個SMS電話號
                                    bool _isNeedSendSms = false;
                                    // 4.編輯A-- > I   沒有SMS電話號, 才需要發SMS, 否則不發 -->OP#21863,編輯戶口內聯絡資料設定
                                    if (__orgStatus == 'A' && AgentDtlResult.wStatus == 'I' && (UcTelVM.TelData.Count() == 0 || UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count == 0)) {
                                        _isNeedSendSms = true;
                                    }
                                    //   6.編輯A  本身沒有電話, 需要轉成I, 發SMS
                                    if (__orgStatus == 'I' && AgentDtlResult.wStatus == 'A') {
                                        _isNeedSendSms = true;
                                    }

                                    if (_isNeedSendSms) {
                                        SetBaseRp _rtnStatusSMS = await _repository.SetProcessAgentStatusChangeSMS(new SetProcessAgentStatusChangeSMSRt() {
                                            pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                                            pUpdBy = __isNew == false ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid,
                                            pAuthBy = __isNew == false ? AgentDtlLogModel.pAuthBy : base.UpdateAuthRid,
                                        });

                                        if (_rtnStatusSMS.msg != "OK") {
                                            ShowMessage(DialogType.Error, Lang.txtSendEmaiFail + "\r\n" + _rtnStatusSMS.msg);
                                        }
                                    }

                                }


                                //Edit need send web password to agent
                                SendAgentWebPasswordTelebet("", "", true);
                                BaseSetSMS(smsModelList);
                            }

                            // New Name Card
                            __UcNameCardVM.wRefRid = _rtn.wResult.RowID;
                            UcNameCardVM.SaveNameCard();




                            //if (_result) {
                            Run_CloseCommand(PopupResultType.Success);
                            //}
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn.msg);
                        }
                    }
                } finally {
                    IsBusy = false;
                    Set_CommandEnable(CommandLst.SaveCommand, true);
                }
                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtMDBoss);
                //}
            }
        }

        private string GenSetAgentExtJson() {
            string _setAgentExtJson = "";
            SetAgentExtRt _rt = new SetAgentExtRt();
            if (UcNationVM.EnteredProvince != null) {
                AgentExtResult.wProvinceCode = UcNationVM.EnteredProvince.wCountryCode;
            }
            if (UcNationVM.EnteredCounty != null) {
                AgentExtResult.wCountyCode = UcNationVM.EnteredCounty.wCountryCode;
            }
            if (UcNationVM.EnteredCity != null) {
                AgentExtResult.wCityCode = UcNationVM.EnteredCity.wCountryCode;
            }

            List<GetAgentExtByAgentCodeInResult> _tempResult = new List<GetAgentExtByAgentCodeInResult>();
            //New mAgentExt model
            if (AgentExtResult == null) {
                GetAgentExtByAgentCodeInRp _agentExtRp = _repository.GetAgentExtByAgentCodeIn(new GetAgentExtByAgentCodeInRt() { pAgentCodeIn = AgentDtlResult.wAgentCodeIn });
                if (_agentExtRp.wLst.Count() > 0) {
                    AgentExtResult = _agentExtRp.wLst.FirstOrDefault();
                } else {
                    AgentExtResult = new GetAgentExtByAgentCodeInResult {
                        wAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                        wMarketLevelType = "EMPTY",
                        wBindingSunAppTel = "",
                        wStoreOutOneTimeLimitAmt = Decimal.Zero,
                        wStoreOutPeriodLimitAmt = Decimal.Zero,
                        //wSunAppTransferLimit = 1000000,
                        wAuRemark = 'N',
                        wIsSpecialCreateAcct = "N",
                        wIsSpecialCreateQualified = "I"
                    };
                }
            }
            _tempResult.Add(AgentExtResult);
            if (_tempResult.Count > 0) {
                _rt = new SetAgentExtRt() { pData = _tempResult.ToArray(), bActionType = _actionType, bMainCompNo = LoginInfo.wCompMainNo };
                _setAgentExtJson = JsonConvert.SerializeObject(_rt);
            }
            return _setAgentExtJson;
        }

        private string GenAgentAuthAccessLstJson() {
            string _setAgentAuthAccessLstJson = "";
            SetAgentAuthAccessRt _rt = new SetAgentAuthAccessRt();

            //2018-06-11 OP#19652 授權人授權項目修改
            List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
            string _agentCodeIn = AgentDtlResult.wAgentCodeIn;
            long _updBy = !__isNew ? (AgentDtlLogModel.pUpdBy ?? 0) : base.UpdateUserRid ?? 0;
            DateTime _updDt = DateTime.UtcNow.AddHours(8);
            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_COMM",
                wValue = AgentAuthAccessResult.wAu_Comm ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_STORE",
                wValue = AgentAuthAccessResult.wAu_Store ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_IOU",
                wValue = AgentAuthAccessResult.wAu_IOU ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_FREE_CAR",
                wValue = AgentAuthAccessResult.wAu_Free_Car ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_CHARGED_CAR",
                wValue = AgentAuthAccessResult.wAu_Charged_Car ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_PLACE_EXPENSE_CATE_F",
                wValue = AgentAuthAccessResult.wAu_Place_Expense_Cate_F ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_SIGNTHE_BILL",
                wValue = AgentAuthAccessResult.wAu_Signthe_Bill ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_ROOM",
                wValue = AgentAuthAccessResult.wAu_Room ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_BOAT",
                wValue = AgentAuthAccessResult.wAu_Boat ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_TICKET",
                wValue = AgentAuthAccessResult.wAu_Ticket ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_FLIGHT",
                wValue = AgentAuthAccessResult.wAu_Flight ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_SHOW_TICKET",
                wValue = AgentAuthAccessResult.wAu_Show_Ticket ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_CHECKIN_BOOKING",
                wValue = AgentAuthAccessResult.wAu_Checkin_Booking ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_PRIVATE_PLANE_BOOKING",
                wValue = AgentAuthAccessResult.wAu_Private_Plane_Booking ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_VISA",
                wValue = AgentAuthAccessResult.wAu_Visa ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_SHOPPING",
                wValue = AgentAuthAccessResult.wAu_Shopping ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_YACHT",
                wValue = AgentAuthAccessResult.wAu_Yacht ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_SUN_TRIP",
                wValue = AgentAuthAccessResult.wAu_Sun_Trip ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_WALLET",
                wValue = AgentAuthAccessResult.wAu_Wallet ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });

            _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                wAgentCodeIn = _agentCodeIn,
                wAuTypeCode = "AU_CHECK_POINT",
                wValue = AgentAuthAccessResult.wAu_Check_Point ? 'Y' : 'N',
                wUpdBy = _updBy,
                wUpdDt = _updDt
            });


            if (_tempAgentAuthAccessLstResult.Count > 0) {
                _rt = new SetAgentAuthAccessRt() { pData = _tempAgentAuthAccessLstResult.ToArray(), bMainCompNo = LoginInfo.wCompMainNo };
                _setAgentAuthAccessLstJson = JsonConvert.SerializeObject(_rt);
            }
            return _setAgentAuthAccessLstJson;
        }

        private void GenAccountInfoAllAlteredStr(GetAgent_ByKeyResult pNewAgent, GetAgent_ByKeyResult pOldAgent, string pNewProvince, string pNewCity, string pNewCounty,
                                                out string pAllAlteredStr, out string pAllAlteredManageStr, out string pAppliedReason) {
            GetAgent_ByKeyResult _newAgent = pNewAgent;
            GetAgent_ByKeyResult _oldAgent = pOldAgent;

            string _newProvince = string.Empty;
            string _newCity = string.Empty;
            string _newCounty = string.Empty;

            string _contentChangeStr = "";
            string _sensitiveContentChangeStr = "";
            SexOptLst _sexOptLst = new SexOptLst();
            AgentStatusLstAll _agentStatusLst = new AgentStatusLstAll();
            string _fromValue, _toValue;

            // AllAlteredStr + AllAlteredManageStr + SensitiveAlteredStr
            _contentChangeStr += Environment.NewLine;
            _sensitiveContentChangeStr += Environment.NewLine;
            if (PageActionType == ActionType.INSERT)
                _sensitiveContentChangeStr += "新增";
            if (AgentDtlResult.wType == "AUTH") {
                _sensitiveContentChangeStr += "授權人";
                //if (PageActionType == ActionType.INSERT)
                _sensitiveContentChangeStr += "(" + _newAgent.wCName + ")";
                _sensitiveContentChangeStr += "\r\n";
            }

            if (_oldAgent.wCName != _newAgent.wCName) {
                _contentChangeStr += "<wtxtAgentCName> \r\n<wtxtFr> " + _oldAgent.wCName + " <wtxtChangeTo> " + _newAgent.wCName + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "中文名稱：" + _newAgent.wCName + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "戶主 " + Environment.NewLine + "由" + _oldAgent.wCName + " 改為 " + _newAgent.wCName + Environment.NewLine;
            }
            if (_oldAgent.wEName != _newAgent.wEName) {
                _contentChangeStr += "<wtxtAgentEName> \r\n<wtxtFr> " + _oldAgent.wEName + " <wtxtChangeTo> " + _newAgent.wEName + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "英文名稱：" + _newAgent.wEName + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "英文名稱 " + Environment.NewLine + "由" + _oldAgent.wEName + " 改為 " + _newAgent.wEName + Environment.NewLine;
            }
            if (_oldAgent.wNickName != _newAgent.wNickName) {
                _contentChangeStr += "<wtxtAgentNickName> \r\n<wtxtFr> " + _oldAgent.wNickName + " <wtxtChangeTo> " + _newAgent.wNickName + Environment.NewLine;
            }
            if (_oldAgent.wSex != _newAgent.wSex) {
                if (_oldAgent.wSex == 'M') {
                    _contentChangeStr += "<wtxtAgentGender> \r\n<wtxtFr> " + "<wtxtAgentGender_M>" + " <wtxtChangeTo> " + "<wtxtAgentGender_F>" + Environment.NewLine;
                } else {
                    _contentChangeStr += "<wtxtAgentGender> \r\n<wtxtFr> " + "<wtxtAgentGender_F>" + " <wtxtChangeTo> " + "<wtxtAgentGender_M>" + Environment.NewLine;
                }
            }
            if (_oldAgent.wBirthDate != _newAgent.wBirthDate) {
                _contentChangeStr += "<wtxtAgentBDay> \r\n<wtxtFr> " + (_oldAgent.wBirthDate != null ? ((DateTime)_oldAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + " <wtxtChangeTo> " + (_newAgent.wBirthDate != null ? ((DateTime)_newAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "出生日期：" + (_newAgent.wBirthDate != null ? ((DateTime)_newAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "出生日期 " + Environment.NewLine + "由" + (_oldAgent.wBirthDate != null ? ((DateTime)_oldAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + " 改為 " + (_newAgent.wBirthDate != null ? ((DateTime)_newAgent.wBirthDate).ToString(ConstantString.STR_DATE) : "") + Environment.NewLine;
            }
            SMSTelNoModel oldTelNoModel = new SMSTelNoModel();
            SMSTelNoModel newTelNoModel = new SMSTelNoModel();

            foreach (UcTelInputModel model in __IVRTelData) {
                char[] telStrList = model.wTel.ToCharArray();
                string encodedTel = "";
                for (int i = telStrList.Length - 1; i >= 0; i--) {
                    if (i < telStrList.Length - 4) {
                        encodedTel = "X" + encodedTel;
                    } else {
                        encodedTel = telStrList[i] + encodedTel;
                    }
                }
                if (model.TEL_GRP_TEL == 'A' || model.TEL_GRP_OTHERS == 'A') {
                    oldTelNoModel.wIVRTel += (oldTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + encodedTel;
                }
                if (model.TEL_GRP_APP == 'A') {
                    oldTelNoModel.wAPPTel += (oldTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + encodedTel;
                }
            }

            foreach (SMSTelModel model in __TelData) {
                char[] telStrList = model.wTel.ToCharArray();
                string encodedTel = "";
                for (int i = telStrList.Length - 1; i >= 0; i--) {
                    if (i < telStrList.Length - 4) {
                        encodedTel = "X" + encodedTel;
                    } else {
                        encodedTel = telStrList[i] + encodedTel;
                    }
                }
                if (model.SMS_GRP_ACCOUNT == 'A') {
                    oldTelNoModel.wTelSMS_Account += (oldTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;

                }
                if (model.SMS_GRP_AGENTUPD == 'A') {
                    oldTelNoModel.wTelSMS_AGENTUPD += (oldTelNoModel.wTelSMS_AGENTUPD.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_IOU == 'A') {
                    oldTelNoModel.wTelSMS_IOU += (oldTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_ROLLING == 'A') {
                    oldTelNoModel.wTelSMS_ROLLING += (oldTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_COMMISSION == 'A') {
                    oldTelNoModel.wTelSMS_COMMISSION += (oldTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_STORE == 'A') {
                    oldTelNoModel.wTelSMS_STORE += (oldTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_BOOKING == 'A') {
                    oldTelNoModel.wTelSMS_BOOKING += (oldTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_EXPENSE == 'A') {
                    oldTelNoModel.wTelSMS_EXPENSE += (oldTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_TELEBET == 'A') {
                    oldTelNoModel.wTelSMS_TELEBET += (oldTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_PROMO == 'A') {
                    oldTelNoModel.wTelSMS_PROMO += (oldTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_OTHER == 'A') {
                    oldTelNoModel.wTelSMS_OTHER += (oldTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }

            }

            foreach (UcTelInputModel model in UsrSMSTel_ByAgentCodeIn_Display) {
                char[] telStrList = model.wTel.ToCharArray();
                string encodedTel = "";
                for (int i = telStrList.Length - 1; i >= 0; i--) {
                    if (i < telStrList.Length - 4) {
                        encodedTel = "X" + encodedTel;
                    } else {
                        encodedTel = telStrList[i] + encodedTel;
                    }
                }
                if (model.TEL_GRP_TEL == 'A' || model.TEL_GRP_OTHERS == 'A') {
                    newTelNoModel.wIVRTel += (newTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + encodedTel;
                }

                if (model.TEL_GRP_APP == 'A') {
                    newTelNoModel.wAPPTel += (newTelNoModel.wIVRTel.Length > 0 ? "," : "") + "(" + model.wSeq + ")+" + model.wDialCode + encodedTel;
                }
            }

            foreach (SMSTelModel model in UsrSMSTel_ByUser_Display) {
                char[] telStrList = model.wTel.ToCharArray();
                string encodedTel = "";
                for (int i = telStrList.Length - 1; i >= 0; i--) {
                    if (i < telStrList.Length - 4) {
                        encodedTel = "X" + encodedTel;
                    } else {
                        encodedTel = telStrList[i] + encodedTel;
                    }
                }
                if (model.SMS_GRP_ACCOUNT == 'A') {
                    newTelNoModel.wTelSMS_Account += (newTelNoModel.wTelSMS_Account.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_AGENTUPD == 'A') {
                    newTelNoModel.wTelSMS_AGENTUPD += (newTelNoModel.wTelSMS_AGENTUPD.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_IOU == 'A') {
                    newTelNoModel.wTelSMS_IOU += (newTelNoModel.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_ROLLING == 'A') {
                    newTelNoModel.wTelSMS_ROLLING += (newTelNoModel.wTelSMS_ROLLING.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_COMMISSION == 'A') {
                    newTelNoModel.wTelSMS_COMMISSION += (newTelNoModel.wTelSMS_COMMISSION.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_STORE == 'A') {
                    newTelNoModel.wTelSMS_STORE += (newTelNoModel.wTelSMS_STORE.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_BOOKING == 'A') {
                    newTelNoModel.wTelSMS_BOOKING += (newTelNoModel.wTelSMS_BOOKING.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_EXPENSE == 'A') {
                    newTelNoModel.wTelSMS_EXPENSE += (newTelNoModel.wTelSMS_EXPENSE.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_TELEBET == 'A') {
                    newTelNoModel.wTelSMS_TELEBET += (newTelNoModel.wTelSMS_TELEBET.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_PROMO == 'A') {
                    newTelNoModel.wTelSMS_PROMO += (newTelNoModel.wTelSMS_PROMO.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
                if (model.SMS_GRP_OTHER == 'A') {
                    newTelNoModel.wTelSMS_OTHER += (newTelNoModel.wTelSMS_OTHER.Length > 0 ? "," : "") + "+" + model.wDialCode + encodedTel;
                }
            }




            if (CompareIsTelChange(_oldAgent.wTel, _newAgent.wTel)) {
                _contentChangeStr += "<wtxtAgentTel> \r\n<wtxtFr> " + _oldAgent.wTel + " <wtxtChangeTo> " + _newAgent.wTel + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "電話號碼：" + _newAgent.wTel + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "電話號碼 " + Environment.NewLine + "由" + _oldAgent.wTel + " 改為 " + _newAgent.wTel + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wIVRTel, newTelNoModel.wIVRTel)) {
                _contentChangeStr += "IVR電話 \r\n<wtxtFr> " + oldTelNoModel.wIVRTel + " <wtxtChangeTo> " + newTelNoModel.wIVRTel + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "IVR電話：" + newTelNoModel.wIVRTel + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "IVR電話 " + Environment.NewLine + "由" + oldTelNoModel.wIVRTel + " 改為 " + newTelNoModel.wIVRTel + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wAPPTel, newTelNoModel.wAPPTel)) {
                _contentChangeStr += "APP電話 \r\n<wtxtFr> " + oldTelNoModel.wAPPTel + " <wtxtChangeTo> " + newTelNoModel.wAPPTel + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "APP電話：" + newTelNoModel.wAPPTel + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "APP電話 " + Environment.NewLine + "由" + oldTelNoModel.wAPPTel + " 改為 " + newTelNoModel.wAPPTel + Environment.NewLine;
            }


            if (CompareIsTelChange(oldTelNoModel.wTelSMS_Account, newTelNoModel.wTelSMS_Account)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Account> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_Account + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_Account + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "戶口號碼：" + newTelNoModel.wTelSMS_Account + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "戶口號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_Account + " 改為 " + newTelNoModel.wTelSMS_Account + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wTelSMS_AGENTUPD, newTelNoModel.wTelSMS_AGENTUPD)) {
                _contentChangeStr += "<wtxtAgentTelSMS_AgentUpd> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_AGENTUPD + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_AGENTUPD + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "戶口修改號碼：" + newTelNoModel.wTelSMS_AGENTUPD + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "戶口修改號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_AGENTUPD + " 改為 " + newTelNoModel.wTelSMS_AGENTUPD + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wTelSMS_IOU, newTelNoModel.wTelSMS_IOU)) {
                _contentChangeStr += "<wtxtAgentTelSMS_IOU> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_IOU + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_IOU + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "貸款號碼：" + newTelNoModel.wTelSMS_IOU + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "貸款號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_IOU + " 改為 " + newTelNoModel.wTelSMS_IOU + Environment.NewLine;
            }
            if (CompareIsTelChange(oldTelNoModel.wTelSMS_ROLLING, newTelNoModel.wTelSMS_ROLLING)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Roll> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_ROLLING + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_ROLLING + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "轉碼SMS號碼：" + newTelNoModel.wTelSMS_ROLLING + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "轉碼SMS號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_ROLLING + " 改為 " + newTelNoModel.wTelSMS_ROLLING + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wTelSMS_COMMISSION, newTelNoModel.wTelSMS_COMMISSION)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Commission> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_COMMISSION + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_COMMISSION + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "佣金號碼：" + newTelNoModel.wTelSMS_COMMISSION + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "佣金號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_COMMISSION + " 改為 " + newTelNoModel.wTelSMS_COMMISSION + Environment.NewLine;
            }
            if (CompareIsTelChange(oldTelNoModel.wTelSMS_STORE, newTelNoModel.wTelSMS_STORE)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Store> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_STORE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_STORE + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "存取號碼：" + newTelNoModel.wTelSMS_STORE + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "存取號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_STORE + " 改為 " + newTelNoModel.wTelSMS_STORE + Environment.NewLine;
            }

            if (CompareIsTelChange(oldTelNoModel.wTelSMS_EXPENSE, newTelNoModel.wTelSMS_EXPENSE)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Exp> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_EXPENSE + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_EXPENSE + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "消費號碼：" + newTelNoModel.wTelSMS_EXPENSE + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "消費號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_EXPENSE + " 改為 " + newTelNoModel.wTelSMS_EXPENSE + Environment.NewLine;
            }
            if (CompareIsTelChange(oldTelNoModel.wTelSMS_PROMO, newTelNoModel.wTelSMS_PROMO)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Promo> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_PROMO + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_PROMO + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "推廣號碼：" + newTelNoModel.wTelSMS_PROMO + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "推廣號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_PROMO + " 改為 " + newTelNoModel.wTelSMS_PROMO + Environment.NewLine;
            }
            if (CompareIsTelChange(oldTelNoModel.wTelSMS_OTHER, newTelNoModel.wTelSMS_OTHER)) {
                _contentChangeStr += "<wtxtAgentTelSMS_Other> \r\n<wtxtFr> " + oldTelNoModel.wTelSMS_OTHER + " <wtxtChangeTo> " + newTelNoModel.wTelSMS_OTHER + Environment.NewLine;
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "其他號碼：" + newTelNoModel.wTelSMS_OTHER + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "其他號碼 " + Environment.NewLine + "由" + oldTelNoModel.wTelSMS_OTHER + " 改為 " + newTelNoModel.wTelSMS_OTHER + Environment.NewLine;
            }

            if (_oldAgent.wIntroducerStaff != _newAgent.wIntroducerStaff) {
                _contentChangeStr += "<wtxtAgentIntroducerStaff> \r\n<wtxtFr> " + _oldAgent.wIntroducerStaff + " <wtxtChangeTo> " + _newAgent.wIntroducerStaff + Environment.NewLine;
            }
            if (_oldAgent.wIDNo != _newAgent.wIDNo) {
                _contentChangeStr += "<wtxtAgentID>\r\n<wtxtFr> <wtxtAgent_" + _oldAgent.wIDType + "> " + _oldAgent.wIDNo + " <wtxtChangeTo> <wtxtAgent_" + _newAgent.wIDType + "> " + _newAgent.wIDNo + Environment.NewLine;
            }

            if (_oldAgent.wIDType != _newAgent.wIDType || _oldAgent.wIDNo != _newAgent.wIDNo) {
                string _newIDType = RollsMary.Share.Global.OptionLst.IDTypeOptionLst.Options.Where(w => w.Key == _newAgent.wIDType).Select(s => s.Title).FirstOrDefault() ?? "";
                string _oldIDType = RollsMary.Share.Global.OptionLst.IDTypeOptionLst.Options.Where(w => w.Key == _oldAgent.wIDType).Select(s => s.Title).FirstOrDefault() ?? "";
                if (PageActionType == ActionType.INSERT && AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "證件：" + _newIDType + " " + _newAgent.wIDNo + Environment.NewLine;
                else
                    _sensitiveContentChangeStr += "證件" + Environment.NewLine + "由" + _oldIDType + " " + _oldAgent.wIDNo + " 改為 " + _newIDType + " " + _newAgent.wIDNo + Environment.NewLine;
            }

            //if (_oldAgent.wPassptExpiry != _newAgent.wPassptExpiry) {
            //    _sensitiveContentChangeStr += Lang.txtIDExpireDate + " " + Environment.NewLine + "由" + (_oldAgent.wPassptExpiry != null ? ((DateTime)_oldAgent.wPassptExpiry).ToString(ConstantString.STR_DATE) : "") + " 改為 " + (_newAgent.wPassptExpiry != null ? ((DateTime)_newAgent.wPassptExpiry).ToString(ConstantString.STR_DATE) : "") + Environment.NewLine;
            //}

            if (_oldAgent.wNationality != _newAgent.wNationality) {
                _fromValue = _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _oldAgent.wNationality).FirstOrDefault().wCName : "";
                _toValue = _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).FirstOrDefault().wCName : "";
                _contentChangeStr += "<wtxtAgentNationality> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
            }
            // Update Later
            /*
            if ((AgentExtResult_ORG.wProvinceCode == null ? "" : AgentExtResult_ORG.wProvinceCode) != (_newProvince == null ? "" : _newProvince)) {
                //_fromValue = ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _oldAgent.wProvince).FirstOrDefault().wTitle : "";
                //_toValue = ProvinceList.Where(q => q.wCode == _newAgent.wProvince).Any() ? ProvinceList.Where(q => q.wCode == _newAgent.wProvince).FirstOrDefault().wTitle : "";
                _fromValue = AgentExtResult_ORG.wProvinceDesc;
                _toValue = _newAgent.wProvinceDesc;
                _contentChangeStr += "<wtxtAgentProvince> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
            }
            if ((AgentExtResult_ORG.wCityCode == null ? "" : AgentExtResult_ORG.wCityCode) != (_newCity == null ? "" : _newCity)) {
                _fromValue = AgentExtResult_ORG.wCityDesc;
                _toValue = _newAgent.wCityDesc;

                //_contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _oldAgent.wCity + " <wtxtChangeTo> " + _newAgent.wCity + Environment.NewLine;
                _contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
            }

            if ((AgentExtResult_ORG.wCountyCode == null ? "" : AgentExtResult_ORG.wCountyCode) != (_newCounty == null ? "" : _newCounty)) {
                _fromValue = AgentExtResult_ORG.wCountyDesc;
                _toValue = _newAgent.wCountyDesc;

                //_contentChangeStr += "<wtxtAgentCity> \r\n<wtxtFr> " + _oldAgent.wCity + " <wtxtChangeTo> " + _newAgent.wCity + Environment.NewLine;
                _contentChangeStr += "<wtxtAgentCounty> \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
            }
            */
            // Update Later

            if (_oldAgent.wLang1 != _newAgent.wLang1) {
                _contentChangeStr += "<wtxtAgentLang1> \r\n<wtxtFr> " + "<wtxtAgentLang_" + _oldAgent.wLang1 + ">" + " <wtxtChangeTo> " + "<wtxtAgentLang_" + _newAgent.wLang1 + ">" + Environment.NewLine;
            }
            //文字訊息
            if (_oldAgent.wWrittenLang != _newAgent.wWrittenLang) {
                _contentChangeStr += "<wtxtAgentWrittenLang> \r\n<wtxtFr> " + "<wtxtWrittenLang_" + _oldAgent.wWrittenLang + ">" + " <wtxtChangeTo> " + "<wtxtWrittenLang_" + _newAgent.wWrittenLang + ">" + Environment.NewLine;
            }
            //聯絡方式
            if (_oldAgent.wContactMethod != _newAgent.wContactMethod) {
                _contentChangeStr += "<wtxtAgentContactMethod> \r\n<wtxtFr> " + "<wtxtwContactMethod_" + _oldAgent.wContactMethod + ">" + " <wtxtChangeTo> " + "<wtxtwContactMethod_" + _newAgent.wContactMethod + ">" + Environment.NewLine;
            }
            //授權身份
            if (_oldAgent.wAuthIdentity != _newAgent.wAuthIdentity) {
                _contentChangeStr += "<wtxtAuthIdentity> \r\n<wtxtFr> " + "<wtxtAuthIdentity_" + _oldAgent.wAuthIdentity + ">" + " <wtxtChangeTo> " + "<wtxtAuthIdentity_" + _newAgent.wAuthIdentity + ">" + Environment.NewLine;
                if (AgentDtlResult.wType == "AUTH") {
                    _fromValue = _oldAgent.wAuthIdentity != null ? Share.Global.OptionLst.AuthIdentityLst.Options.Where(q => q.Key == (_oldAgent.wAuthIdentity)).FirstOrDefault().Title : "";
                    _toValue = _newAgent.wAuthIdentity != null ? Share.Global.OptionLst.AuthIdentityLst.Options.Where(q => q.Key == (_newAgent.wAuthIdentity)).FirstOrDefault().Title : "";

                    if (PageActionType == ActionType.INSERT)
                        _sensitiveContentChangeStr += "授權身份：" + _toValue + Environment.NewLine;
                    else
                        _sensitiveContentChangeStr += "授權身份 " + Environment.NewLine + "由" + _fromValue + " 改為 " + _toValue + Environment.NewLine;
                }
            }

            string _contentChangeStr_Manage = "";
            _contentChangeStr_Manage += Environment.NewLine;
            if (_oldAgent.wStatus != _newAgent.wStatus) {
                string _statusStr = "<wtxtAgentStatus>"; // (__orgAgent.wType == "AGENT") ? "<wtxtAgentStatus>" : "<wtxtAuthoriserStatus>";
                _fromValue = _agentStatusLst.Where(q => q.Key == _oldAgent.wStatus.ToString()).Any() ? _agentStatusLst.Where(q => q.Key == _oldAgent.wStatus.ToString()).FirstOrDefault().Title : "";
                _toValue = _agentStatusLst.Where(q => q.Key == _newAgent.wStatus.ToString()).Any() ? _agentStatusLst.Where(q => q.Key == _newAgent.wStatus.ToString()).FirstOrDefault().Title : "";
                _contentChangeStr_Manage += _statusStr + " \r\n<wtxtFr> " + _fromValue + " <wtxtChangeTo> " + _toValue + Environment.NewLine;
                if (AgentDtlResult.wType == "AUTH")
                    _sensitiveContentChangeStr += "狀態：" + _toValue + Environment.NewLine;
            }

            if (_newAgent.wType == "AUTH") {
                //2018-06-29 授權新修改SMS模板
                //賬房授權
                string _oldAccountAuthAction = "";
                string _newAccountAuthAction = "";

                //消費授權
                string _oldExpAuthAction = "";
                string _newExpAuthAction = "";

                // _oldAuthAction += _oldAgent.wau_ == 'Y' ? "<wtxtAuComm> " : "";
                //賬房授權
                _oldAccountAuthAction += __orgAgentAuthAccess.wAu_Comm ? "<wtxtAu_Comm>、" : "";
                _oldAccountAuthAction += __orgAgentAuthAccess.wAu_Store ? "<wtxtAu_Store>、" : "";
                _oldAccountAuthAction += __orgAgentAuthAccess.wAu_IOU ? "<wtxtAu_IOU>、" : "";
                _oldAccountAuthAction += _oldAgent.wAuOther == 'Y' ? ("<wtxtAu_Other>-" + _oldAgent.wAuOtherRemark + "、") : "";

                _newAccountAuthAction += AgentAuthAccessResult.wAu_Comm ? "<wtxtAu_Comm>、" : "";
                _newAccountAuthAction += AgentAuthAccessResult.wAu_Store ? "<wtxtAu_Store>、" : "";
                _newAccountAuthAction += AgentAuthAccessResult.wAu_IOU ? "<wtxtAu_IOU>、" : "";
                _newAccountAuthAction += _newAgent.wAuOther == 'Y' ? ("<wtxtAu_Other>-" + _newAgent.wAuOtherRemark + "、") : "";

                string _oldAccountAuthAction_Sensitive = "";
                string _newAccountAuthAction_Sensitive = "";
                _oldAccountAuthAction_Sensitive += __orgAgentAuthAccess.wAu_Comm ? "取佣、" : "";
                _oldAccountAuthAction_Sensitive += __orgAgentAuthAccess.wAu_Store ? "取存碼、" : "";
                _oldAccountAuthAction_Sensitive += __orgAgentAuthAccess.wAu_IOU ? "簽貸款、" : "";
                _oldAccountAuthAction_Sensitive += _oldAgent.wAuOther == 'Y' ? ("其他-" + _oldAgent.wAuOtherRemark + "、") : "";

                _newAccountAuthAction_Sensitive += AgentAuthAccessResult.wAu_Comm ? "取佣、" : "";
                _newAccountAuthAction_Sensitive += AgentAuthAccessResult.wAu_Store ? "取存碼、" : "";
                _newAccountAuthAction_Sensitive += AgentAuthAccessResult.wAu_IOU ? "簽貸款、" : "";
                _newAccountAuthAction_Sensitive += _newAgent.wAuOther == 'Y' ? ("其他-" + _newAgent.wAuOtherRemark + "、") : "";

                //消費
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Room ? "<wtxtAu_Room>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Free_Car ? "<wtxtAu_Free_Car>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Charged_Car ? "<wtxtAu_Charged_Car>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Place_Expense_Cate_F ? "<wtxtAu_Place_Expense_Cate_F>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Signthe_Bill ? "<wtxtAu_Signthe_Bill>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Boat ? "<wtxtAu_Boat>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Show_Ticket ? "<wtxtAu_Show_Ticket>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Ticket ? "<wtxtAu_Ticket>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Flight ? "<wtxtAu_Flight>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Private_Plane_Booking ? "<wtxtAu_Private_Plane_Booking>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Checkin_Booking ? "<wtxtAu_Checkin_Booking>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Visa ? "<wtxtAu_Visa>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Shopping ? "<wtxtAu_Shopping>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Yacht ? "<wtxtAu_Yacht>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Sun_Trip ? "<wtxtAu_Sun_Trip>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Wallet ? "<wtxtAu_Wallet>、" : "";
                //_oldExpAuthAction += __orgAgentAuthAccess.wAu_Check_Point ? "<txtAu_Check_Point>、" : "";
                //_oldExpAuthAction += __orgAgentExt.wAuRemark == 'Y' ? ("<wtxtAu_Remark>-" + __orgAgentExt.wAuRemarkValue + "、") : "";

                //_newExpAuthAction += AgentAuthAccessResult.wAu_Room ? "<wtxtAu_Room>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Free_Car ? "<wtxtAu_Free_Car>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Charged_Car ? "<wtxtAu_Charged_Car>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Place_Expense_Cate_F ? "<wtxtAu_Place_Expense_Cate_F>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Signthe_Bill ? "<wtxtAu_Signthe_Bill>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Boat ? "<wtxtAu_Boat>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Show_Ticket ? "<wtxtAu_Show_Ticket>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Ticket ? "<wtxtAu_Ticket>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Flight ? "<wtxtAu_Flight>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Private_Plane_Booking ? "<wtxtAu_Private_Plane_Booking>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Checkin_Booking ? "<wtxtAu_Checkin_Booking>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Visa ? "<wtxtAu_Visa>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Shopping ? "<wtxtAu_Shopping>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Yacht ? "<wtxtAu_Yacht>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Sun_Trip ? "<wtxtAu_Sun_Trip>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Wallet ? "<wtxtAu_Wallet>、" : "";
                //_newExpAuthAction += AgentAuthAccessResult.wAu_Check_Point ? "<txtAu_Check_Point>、" : "";
                //_newExpAuthAction += AgentExtResult.wAuRemark == 'Y' ? ("<wtxtAu_Remark>-" + AgentExtResult.wAuRemarkValue + "、") : "";


                /*
                賬房授權   wtxtCageAuth
                消費授權   wtxtExpAuth 
                 */
                if (_oldAccountAuthAction != _newAccountAuthAction || _oldExpAuthAction != _newExpAuthAction) {
                    string _authActionStr = "<wtxtAuthAction>\r\n";
                    _contentChangeStr += _authActionStr;
                    if (_oldAccountAuthAction != _newAccountAuthAction) {
                        _contentChangeStr += "<wtxtCageAuth> <wtxtFr>" + ReplaceLastLetter(_oldAccountAuthAction, "、", "。") + " <wtxtChangeTo> " + ReplaceLastLetter(_newAccountAuthAction, "、", "。");
                        //if (_oldAgent.wAuthIdentity != _newAgent.wAuthIdentity) {
                        if (PageActionType == ActionType.INSERT) {
                            _sensitiveContentChangeStr += "帳房授權：" + _newAccountAuthAction_Sensitive + Environment.NewLine;
                        } else {
                            _sensitiveContentChangeStr += "帳房授權 " + Environment.NewLine + "由" + _oldAccountAuthAction_Sensitive + " 改為 " + _newAccountAuthAction_Sensitive + Environment.NewLine;
                        }
                        //}
                    }
                    //if (_oldExpAuthAction != _newExpAuthAction) {
                    //    _contentChangeStr += "<wtxtExpAuth> <wtxtFr>" + ReplaceLastLetter(_oldExpAuthAction, "、", "。") + " <wtxtChangeTo> " + ReplaceLastLetter(_newExpAuthAction, "、", "。");
                    //    if (_oldAgent.wAuthIdentity != _newAgent.wAuthIdentity) {
                    //        if (PageActionType == ActionType.INSERT)

                    //                else

                    //    }
                    //}
                    _contentChangeStr += Environment.NewLine;

                }
            }

            if (!string.IsNullOrEmpty(_contentChangeStr)) {
                _contentChangeStr = _contentChangeStr.Substring(0, _contentChangeStr.Length - 2);
            }
            if (!string.IsNullOrEmpty(_contentChangeStr_Manage)) {
                _contentChangeStr_Manage = _contentChangeStr_Manage.Substring(0, _contentChangeStr_Manage.Length - 2);
            }

            pAllAlteredStr = _contentChangeStr;
            pAllAlteredManageStr = _contentChangeStr_Manage;
            pAppliedReason = _sensitiveContentChangeStr;

        }

        private string ReplaceLastLetter(string pString, string pOldLastStr, string pNewLastStr) {
            if (string.IsNullOrEmpty(pString) || pString.Length == 0 || !pString.EndsWith(pOldLastStr)) {
                return pString;
            }
            return pString.Substring(0, pString.Length - 1) + pNewLastStr;
        }

        public void SendSMSAgentType(GetAgent_ByKeyResult _orgAgent, GetAgent_ByKeyResult _newAgent) {
            string _contentChangeStr = "";
            _contentChangeStr += Environment.NewLine;
            bool isSendSMS = false;

            try {
                SMSAgentUpdateChangeModel _org = new SMSAgentUpdateChangeModel {
                    wAgentType = _orgAgent.wAgentType,
                    wMarketLevelType = AgentExtResult_ORG.wMarketLevelType,
                    wIsPatron = AgentExtResult_ORG.wIsPatron,
                    wNationality = _countryList.Where(q => q.wCountryCode == _orgAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _orgAgent.wNationality).FirstOrDefault().wCName : "",
                    wProvince = AgentExtResult_ORG.wProvinceDesc,
                    wCity = AgentExtResult_ORG.wCityDesc,
                    wCounty = AgentExtResult_ORG.wCountyDesc,
                    wNickName = _orgAgent.wNickName ?? "",
                    wMDBossPhoto = "",
                    wEmail = _orgAgent.wEmail,
                    wQQ = _orgAgent.wQQ,
                    wWeChat = _orgAgent.wWeChat,
                    wWhatsApp = _orgAgent.wWhatsapp,
                    wLINE = _orgAgent.wLine
                };


                SMSAgentUpdateChangeModel _new = new SMSAgentUpdateChangeModel {
                    wAgentType = _newAgent.wAgentType,
                    wMarketLevelType = AgentExtResult.wMarketLevelType,
                    wIsPatron = AgentExtResult.wIsPatron,
                    wNationality = _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).Any() ? _countryList.Where(q => q.wCountryCode == _newAgent.wNationality).FirstOrDefault().wCName : "",
                    wProvince = _newAgent.wProvinceDesc ?? "",
                    wCity = _newAgent.wCityDesc ?? "",
                    wCounty = _newAgent.wCountyDesc ?? "",
                    wNickName = _newAgent.wNickName ?? "",
                    wMDBossPhoto = "",
                    wEmail = _newAgent.wEmail,
                    wQQ = _newAgent.wQQ,
                    wWeChat = _newAgent.wWeChat,
                    wWhatsApp = _newAgent.wWhatsapp,
                    wLINE = _newAgent.wLine
                };

                _contentChangeStr += GetSMSAgentUpdateContentStr(_org, _new, ref isSendSMS);

                if (isSendSMS) {
                    if (smsModelList == null)
                        smsModelList = new List<SetSMSModel>();

                    SetSMSModel _smsModel = new SetSMSModel();
                    _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                    _smsModel.SMSType = SMSTemplateType.SMS_AGENTTYPE;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = AgentDtlResult.RowID;

                    SMSAgentUpdateModel _smsTmp = new SMSAgentUpdateModel();
                    _smsTmp.wAgentCode = AgentDtlResult.wAgentCode;
                    _smsTmp.wAgentCName = AgentDtlResult.wCName;
                    _smsTmp.wAgentEName = AgentDtlResult.wEName;
                    //_smsTmp.wType = AgentDtlResult.wType;
                    _smsTmp.wChangedContent = _contentChangeStr;
                    _smsTmp.wCageCName = LoginInfo.wCageCName;
                    _smsTmp.wCageEName = LoginInfo.wCageEName;
                    _smsTmp.wCurDateTime = AgentDtlResult.wUpdDt ?? DateTime.UtcNow.AddHours(8);
                    _smsModel.pAgnetUpdateModel = _smsTmp;
                    _smsModel.pUpdBy = !__isNew ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;

                    smsModelList.Add(_smsModel);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }

        }

        private void SendAgentWebPasswordTelebet(string pLineGrp, string pShareGrp, bool pIsResend) {
            if ((!(pLineGrp == "V" || pShareGrp.StartsWith("ZU"))) && IsSendSMS == true) {
                if (__IsGenWebPassword) {
                    if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                        if (pIsResend) {//2019-07-31 R#60822,重設代理登入密碼（代理戶口）（E城）
                            SCMv3SendTelbAgentResetWebPasswordSMS(AgentDtlResult.wAgentCodeIn);
                        } else {
                            SCMv3SendTelbAgentWebPasswordSMS(AgentDtlResult.wAgentCodeIn);
                        }
                    } else {
                        List<object> _smsResultList = new List<object>();
                        if (smsModelList == null)
                            smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                        Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                        _smsModel.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                        _smsModel.SMSType = SMSTemplateType.SMS_TELB_AGENT_WEBPW;
                        _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                        _smsModel.ActionType = 'I';
                        _smsModel.pUpdBy = !__isNew ? AgentDtlLogModel.pUpdBy : base.UpdateUserRid ?? 0;
                        smsModelList.Add(_smsModel);
                    }
                }
            }
        }

        private async void SCMv3SendTelbAgentWebPasswordSMS(string pAgentCodeIn) {
            try {
                SendTelbAgentWebPasswordSMSRt _rt = new SendTelbAgentWebPasswordSMSRt() { };
                _rt.pAgentCodeIn = pAgentCodeIn;
                SendTelbAgentWebPasswordSMSRp _c = await _repository.SendTelbAgentWebPasswordSMSAsync(_rt);
                if (_c.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }

        private async void SCMv3SendTelbAgentResetWebPasswordSMS(string pAgentCodeIn) {
            try {
                SendTelbAgentResetWebPasswordSMSRt _rt = new SendTelbAgentResetWebPasswordSMSRt() { };
                _rt.pAgentCodeIn = pAgentCodeIn;
                SendTelbAgentResetWebPasswordSMSRp _c = await _repository.SendTelbAgentResetWebPasswordSMSAsync(_rt);
                if (_c.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }

        private bool CompareIsTelChange(string _oldTel, string _newTel) {
            bool result = false;
            if (_oldTel == null || _newTel == null) {
                if (string.IsNullOrEmpty(_oldTel) == true && string.IsNullOrEmpty(_newTel) == true) {// null和""算沒改變
                    result = false;
                } else {
                    result = true;
                }
            } else {
                string[] _newTelList = _newTel.Split(',');
                string[] _oldTelList = _oldTel.Split(',');

                if (_newTelList.Length != _oldTelList.Length)
                    result = true;

                for (int i = 0; i < _newTelList.Length; i++) {
                    if (!_oldTelList.Contains(_newTelList[i]))
                        result = true;
                }
            }

            return result;
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == "AGENTREMARKHISDTL") {
                    if (AgentDtlResult != null && (AgentDtlResult.wType == "AGENT" || AgentDtlResult.wType == "STORE" || AgentDtlResult.wType == "STOREC") && !string.IsNullOrEmpty(AgentDtlResult.wAgentCodeIn)) {
                        LoadAgentRemarkHis(AgentDtlResult.wAgentCodeIn);
                    }
                } else if (pFunctionCd == ViewModelCode.AGENTJUNKETDTL) {
                    LoadAgentJunket(AgentDtlResult.wAgentCodeIn);
                } else if (pFunctionCd == ViewModelCode.AGENTJUNKETSALESDTL) {
                    LoadAgentJunketSales(AgentDtlResult.wAgentCodeIn);
                } else if (FunctionCd == "PopupIVR") {
                    __currentIVRPwd = "";
                } else if (pFunctionCd == ViewModelCode.POPUPADDRESS) {
                    if (pRtn.bData is PopupAddressModel) {
                        PopupAddressModel _data = (PopupAddressModel)pRtn.bData;
                        switch (_data.AddressType) {
                            case AddressType.Nationality:
                                //Check Origin Nationality.
                                if ((AgentDtlResult.wNationality == "HKG" && _data.wCode != "HKG") || (AgentDtlResult.wNationality == "MAC" && _data.wCode != "MAC")) {
                                    AgentDtlResult.wCounty = "";
                                    AgentDtlResult.wCity = "";
                                }
                                AgentDtlResult.wNationality = _data.wCode;
                                AgentDtlResult.wNationalityDesc = _data.wCName;
                                if (AgentDtlResult.wNationality != "CHN") {
                                    AgentExtResult.wProvinceCode = "";
                                    AgentExtResult.wProvinceDesc = "";
                                    AgentDtlResult.wProvince = "";
                                    AgentDtlResult.wProvinceDesc = "";
                                    AgentExtResult.wCityCode = "";
                                    AgentExtResult.wCityDesc = "";
                                    AgentExtResult.wCountyCode = "";
                                    AgentExtResult.wCountyDesc = "";
                                    AgentExtResult.wStreetCode = "";
                                    AgentExtResult.wStreetDesc = "";
                                }
                                this.ChangeDetailAddressVisibility = AgentDtlResult.wNationality == "CHN" ? Visibility.Visible : Visibility.Collapsed;
                                if (AgentDtlResult.wNationality == "HKG" || AgentDtlResult.wNationality == "MAC") {
                                    AgentDtlResult.wCounty = AgentDtlResult.wNationality == "HKG" ? Lang.txtHK : Lang.txtMAC;
                                    AgentDtlResult.wCity = AgentDtlResult.wNationality == "HKG" ? Lang.txtHK : Lang.txtMAC;
                                }
                                break;
                            case AddressType.BirthNationality:
                                AgentDtlResult.wProvince = _data.wCode;
                                AgentDtlResult.wProvinceDesc = _data.wCName;
                                break;
                            case AddressType.PlaceOfIssue:
                                AgentExtResult.wPlaceOfIssue = _data.wCode;
                                AgentExtResult.wPlaceOfIssueDesc = _data.wCName;
                                break;
                            case AddressType.Address:
                                AgentDtlResult.wAddress = _data.wCName;
                                break;
                            case AddressType.Province:
                                if (AgentExtResult.wProvinceCode != _data.wCode) {
                                    AgentExtResult.wCityCode = "";
                                    AgentExtResult.wCityDesc = "";
                                    AgentExtResult.wCountyCode = "";
                                    AgentExtResult.wCountyDesc = "";
                                    AgentExtResult.wStreetCode = "";
                                    AgentExtResult.wStreetDesc = "";
                                    AgentExtResult.wProvinceCode = _data.wCode;
                                    AgentExtResult.wProvinceDesc = _data.wCName;
                                }
                                break;
                            case AddressType.City:
                                if (AgentExtResult.wCityCode != _data.wCode) {
                                    AgentExtResult.wCountyCode = "";
                                    AgentExtResult.wCountyDesc = "";
                                    AgentExtResult.wStreetCode = "";
                                    AgentExtResult.wStreetDesc = "";
                                    AgentExtResult.wCityCode = _data.wCode;
                                    AgentExtResult.wCityDesc = _data.wCName;
                                }
                                break;
                            case AddressType.County:
                                if (AgentExtResult.wCityCode != _data.wCode) {
                                    AgentExtResult.wStreetCode = "";
                                    AgentExtResult.wStreetDesc = "";
                                    AgentExtResult.wCountyCode = _data.wCode;
                                    AgentExtResult.wCountyDesc = _data.wCName;
                                }
                                break;
                            case AddressType.Street:
                                AgentExtResult.wStreetCode = _data.wCode;
                                AgentExtResult.wStreetDesc = _data.wCName;
                                break;
                        }
                    }
                } else if (pFunctionCd == ViewModelCode.AGENTSMSMESSAGE) {
                    LoadUsrSMSGeoupSet(AgentDtlResult.wAgentCodeIn);
                    LoadUsrSMSTel_ByUser(AgentDtlResult.wAgentCodeIn);
                } else if (pFunctionCd == ViewModelCode.AGENTSMSMESSAGEWITHTEL) {
                    LoadUsrSMSGeoupSet(AgentDtlResult.wAgentCodeIn);
                    LoadUsrSMSTel_ByUser(AgentDtlResult.wAgentCodeIn);
                    LoadUsrSMSTel_ByAgentCodeIn(AgentDtlResult.wAgentCodeIn);
                } else if (pFunctionCd == ViewModelCode.AGENTLOGCHANGEDTL) {
                    if (pRtn.bData is PopupAgentDtlLogModel) {
                        AgentDtlLogModel = (PopupAgentDtlLogModel)pRtn.bData;
                        SaveData();
                        base.Run_SaveCommand();
                    }
                }
            } else {
                if (FunctionCd == "PopupIVR") {
                    if (__currentIVRPwd != "") {
                        AgentDtlResult.wIVRPwd = __currentIVRPwd;
                        __currentIVRPwd = "";
                    }
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam is Base.Model.EditAgentRemarkHisMessage) {
                CreatePopup(typeof(AgentRemarkHisDtlView), "AgentRemarkRtn", pParam, true, pParam.bActionType);
            } else if (pParam is EditAgentManagerMessage) {
                CreatePopup(typeof(AgentManagerView), "", pParam, true, pParam.bActionType);
            } else if (pFunctionCd == ViewModelCode.AGENTJUNKETLST) {
                CreatePopup(typeof(AgentJunketDtlView), ViewModelCode.AGENTJUNKETLST, pParam, true, pParam.bActionType);
            } else if (pFunctionCd == ViewModelCode.AGENTJUNKETSALESLST) {
                CreatePopup(typeof(AgentJunketSalesDtlView), ViewModelCode.AGENTJUNKETSALESLST, pParam, true, pParam.bActionType);
            } else if (pFunctionCd == ViewModelCode.AGENTMEMBERCARDOTHER) {
                SaveData();
            } else if (pFunctionCd == ViewModelCode.APPLICATIONFORM) {
                string strExtend = "";
                if (AgentDtlResult != null) {
                    strExtend = string.Format("pReport={0}&pAgentCodeIn={1}", "RACCAPPFORM", AgentDtlResult.wAgentCodeIn);
                }
                Call_ActiveReport(strExtend, base.FunctionCd, Lang.txtPrintAppForm);
            } else if (pFunctionCd == ViewModelCode.IVR) {
                if (pActionType == "CLICK_RESET") {
                    bool rtnResult = false;

                    if (SysInfo.IsTelB) {
                        rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                            IVRType = IVRType.RESET_PWD,
                            pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                            pUpLvlAgentCodeIn = AgentDtlResult.wUpLvlAgentCodeIn,
                            pType = AgentDtlResult.wType,
                            pUpdBy = base.UpdateUserRid ?? 0

                        });
                    } else {
                        rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                            IVRType = IVRType.RESET_PWD,
                            pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                            pUpLvlAgentCodeIn = AgentDtlResult.wUpLvlAgentCodeIn,
                            pType = AgentDtlResult.wType,
                            pUpdBy = base.UpdateUserRid ?? 0

                        });
                    }

                    if (rtnResult)
                        base.Run_CloseCommand(PopupResultType.Success);
                } else if (pActionType == "CLICK_FIRST_SET") {
                    bool rtnResult = false;
                    if (SysInfo.IsTelB) {
                        rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVR_TelBView), "ResetIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                            IVRType = IVRType.FIRST_SET_PWD,
                            pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                            pUpLvlAgentCodeIn = AgentDtlResult.wUpLvlAgentCodeIn,
                            pType = AgentDtlResult.wType,
                            pUpdBy = base.UpdateUserRid ?? 0
                        });
                    } else {
                        rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ResetIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                            IVRType = IVRType.FIRST_SET_PWD,
                            pAgentCodeIn = AgentDtlResult.wAgentCodeIn,
                            pUpLvlAgentCodeIn = AgentDtlResult.wUpLvlAgentCodeIn,
                            pType = AgentDtlResult.wType,
                            pUpdBy = base.UpdateUserRid ?? 0
                        });
                    }
                    if (rtnResult)
                        base.Run_CloseCommand(PopupResultType.Success);
                }
            } else if (pActionType == "LOGCHANGE") {
                var selectedAreas = OverseasAreaList.Where(x => x.wIsSelected == true);
                var _orderNumTel = Share.Global.OptionLst.AgentDtlFieldNameOptLst.Options.Where(q => q.Key == "TEL_GRP_").FirstOrDefault().KeyID;
                var _orderNumSMS = Share.Global.OptionLst.AgentDtlFieldNameOptLst.Options.Where(q => q.Key == "SMS_GRP_").FirstOrDefault().KeyID;
                var _orderNumRelation = Share.Global.OptionLst.AgentDtlFieldNameOptLst.Options.Where(q => q.Key == "wRelation").FirstOrDefault().KeyID;
                string _bindingSunAppTel = string.Empty;
                string _newProvince = string.Empty;
                string _newCity = string.Empty;
                string _newCounty = string.Empty;
                List<string> _ignoreProp = new List<string> { "wIsEnable" };

                string _selectedAreas = string.Join(",", selectedAreas.Select(s => s.wCode));
                _selectedAreas += (!string.IsNullOrEmpty(OverseasTimesOthers)) ? ((!string.IsNullOrEmpty(_selectedAreas) ? "," : "") + "OTHERS|" + OverseasTimesOthers + "|") : "";

                AgentDtlResult.wRelateAgentCodeIn = UcAgentCdVM1.wAgentCodeIn;
                AgentDtlResult.wIntroducerCodeIn = UcAgentCdVM2.wAgentCodeIn;
                AgentDtlResult.wIntroducerCodeIn2 = UcAgentCdVM3.wAgentCodeIn;
                AgentExtResult.wReferrerProfileRID = UcAgentReferrerCdVM.wReferrerProfileRID;
                wRelateAgentCodeDisplay = UcAgentCdVM1.wAgentCode_DisPlay;
                wIntroducerCodeDisplay = UcAgentCdVM2.wAgentCode_DisPlay;
                wIntroducerCodeDisplay2 = UcAgentCdVM3.wAgentCode_DisPlay;
                wReferrerNoDisplay = UcAgentReferrerCdVM.wReferrerNo_DisPlay;
                AgentDtlResult.wOverseasArea = _selectedAreas;
                AgentDtlResult.wIsShareGrp = AgentDtlResult.wIsShareGrp == 'N' ? ' ' : AgentDtlResult.wIsShareGrp;
                if (UcNationVM.EnteredCountry != null) {
                    AgentDtlResult.wNationalityDesc = UcNationVM.EnteredCountry.wCName ?? "";
                }
                if (UcNationVM.EnteredProvince != null) {
                    AgentExtResult.wProvinceDesc = UcNationVM.EnteredProvince.wCName;
                }
                if (UcNationVM.EnteredCounty != null) {
                    AgentExtResult.wCountyDesc = UcNationVM.EnteredCounty.wCName;
                }
                if (UcNationVM.EnteredCity != null) {
                    AgentExtResult.wCityDesc = UcNationVM.EnteredCity.wCName;
                }
                List<AgentUpdateInfoViewModel> _agentChangedField = new List<AgentUpdateInfoViewModel>();
                _agentChangedField = CompareTwoModel(AgentDtlResult, AgentDtlResult_ORG, "AgentDtl");
                List<AgentUpdateInfoViewModel> _agentExtChangedField = new List<AgentUpdateInfoViewModel>();
                _agentExtChangedField = CompareTwoModel(AgentExtResult, AgentExtResult_ORG, "AgentExt");
                List<AgentUpdateInfoViewModel> _agentAuthAccessChangedField = new List<AgentUpdateInfoViewModel>();
                _agentAuthAccessChangedField = CompareTwoModel(AgentAuthAccessResult, AgentAuthAccessResult_ORG, "AgentAuthAccess");

                Cal_UsrSMSTel_ByUser();
                Cal_UsrSMSTel_ByAgentCodeIn();
                Cal_MTBUsrSMSTel_ByAgentCodeIn();
                Fill_SMSTel();
                List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangedList = UsrSMSTel_ByUser.GetChange().ToList();
                List<GetUsrSMSGroupSetResult> _usrSMSGroupChangedList = UsrSMSGroupSet.GetChangeOnIgnore(_ignoreProp).ToList();

                if (UcTelInputVM != null && UcTelInputVM.InputDataList != null) {
                    //_usrSMSTelChangedList.AddRange(UsrSMSTel_ByAgentCodeIn.GetChange().Where(w => w.RecordState != "N").Select(s => s.CastWithPropertyNames<GetUsrSMSTel_ByUserResult>()).ToList());
                    _usrSMSTelChangedList.AddRange(UsrSMSTel_ByAgentCodeIn.GetChange().Select(s => s.CastWithPropertyNames<GetUsrSMSTel_ByUserResult>()).ToList());
                }
                if (_usrSMSTelChangedList.Count() > 0) {
                    foreach (GetUsrSMSTel_ByUserResult item in _usrSMSTelChangedList) {
                        var _optionList = Share.Global.OptionLst.AgentDtlFieldNameOptLst.Options.Where(q => q.Key == item.wSMSGrp).FirstOrDefault();
                        _agentChangedField.Add(new AgentUpdateInfoViewModel {
                            Type = Lang.txtBasicInfo,
                            ObjectName = item.wSMSGrp.StartsWith("SMS_GRP_") ? Lang.txtSMSTypeSet : Lang.global_txtTel,
                            Action = item.RecordState == "I" ? "INSERT" : (item.RecordState == "U" ? "EDIT" : "DELETE"),
                            OldVaue = item.RecordState == "I" ? "" : "(" + item.wSeq + ")" + item.wDialCode + "-" + item.wTel + "(" + _optionList.Title + ")",
                            NewValue = item.RecordState == "I" ? "(" + item.wSeq + ")" + item.wDialCode + "-" + item.wTel + "(" + _optionList.Title + ")" : "",
                            OrderNum = _orderNumTel,
                        });
                    }
                }

                if (_usrSMSGroupChangedList.Count() > 0) {
                    foreach (GetUsrSMSGroupSetResult item in _usrSMSGroupChangedList) {
                        var _groupNameDisplay = Share.Global.OptionLst.SMSGroupTypeLst.Options_Agent.Where(q => q.Key == item.wSMSGrp).FirstOrDefault().Title;

                        _agentChangedField.Add(new AgentUpdateInfoViewModel {
                            Type = Lang.txtBasicInfo,
                            ObjectName = (item.wOutputType == "APP_UO" ? Lang.txtApp : Lang.global_btnSMS) + "(" + _groupNameDisplay + ")",
                            Action = "EDIT",
                            OldVaue = item.wStatus.ToString() == "A" ? Lang.txtUnChecked : Lang.txtChecked,
                            NewValue = item.wStatus.ToString() == "A" ? Lang.txtChecked : Lang.txtUnChecked,
                            OrderNum = _orderNumSMS,
                        });
                    }
                }

                agentDtlTranLogDetailList = (from f in _agentChangedField
                                             select new GetTranLogDetailResult {
                                                 wType = f.Type,
                                                 wAction = f.Action,
                                                 wCurDateTime = DateTime.UtcNow.AddHours(8),
                                                 wNewValue = f.NewValue,
                                                 wObjectName = f.ObjectName,
                                                 wOldValue = f.OldVaue,
                                                 wStatus = 'I',
                                                 wTranLogRowID = 0,
                                                 wUpdDT = DateTime.UtcNow.AddHours(8)
                                             }).ToList();

                if (_agentExtChangedField.Count() > 0) {
                    _agentChangedField.AddRange(_agentExtChangedField);
                }

                agentExtTranLogDetailList = (from f in _agentExtChangedField
                                             select new GetTranLogDetailResult {
                                                 wType = f.Type,
                                                 wAction = f.Action,
                                                 wCurDateTime = DateTime.UtcNow.AddHours(8),
                                                 wNewValue = f.NewValue,
                                                 wObjectName = f.ObjectName,
                                                 wOldValue = f.OldVaue,
                                                 wStatus = 'I',
                                                 wTranLogRowID = 0,
                                                 wUpdDT = DateTime.UtcNow.AddHours(8)
                                             }).ToList();

                if (_agentAuthAccessChangedField.Count() > 0) {
                    _agentChangedField.AddRange(_agentAuthAccessChangedField);
                }

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                    var _orgItem = __SMSEXPData.Where(x => x.wTemplateType == _rec.wTemplateType).FirstOrDefault();
                    if (_orgItem.wStatus != _rec.wStatus) {
                        _agentChangedField.Add(new AgentUpdateInfoViewModel {
                            Type = Lang.txtBasicInfo,
                            ObjectName = Lang.txtEXPSMS + "(" + _rec.wTemplateTypeName + ")",
                            Action = "EDIT",
                            OldVaue = _rec.wStatus == "A" ? Lang.txtUnChecked : Lang.txtChecked,
                            NewValue = _rec.wStatus == "A" ? Lang.txtChecked : Lang.txtUnChecked,
                            OrderNum = _orderNumSMS,
                        });
                    }
                }


                foreach (GetCRMAgentSMSPreferenceResult _recCRM in UcTelVM.SMSCRMData) {
                    var _orgItemCRM = __SMSCRMData.Where(x => x.wTemplateType == _recCRM.wTemplateType).FirstOrDefault();
                    if (_orgItemCRM.wStatus != _recCRM.wStatus) {
                        _agentChangedField.Add(new AgentUpdateInfoViewModel {
                            Type = Lang.txtBasicInfo,
                            ObjectName = Lang.txtCRMSMS + "(" + _orgItemCRM.wTemplateTypeName + ")",
                            Action = "EDIT",
                            OldVaue = _recCRM.wStatus == "A" ? Lang.txtUnChecked : Lang.txtChecked,
                            NewValue = _recCRM.wStatus == "A" ? Lang.txtChecked : Lang.txtUnChecked,
                            OrderNum = _orderNumSMS,
                        });
                    }
                }

                bool _relation = !String.IsNullOrEmpty(AgentDtlResult.wRelation) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeName) || !String.IsNullOrEmpty(AgentDtlResult.wRelativeDepartment);
                bool _relation_ORG = !String.IsNullOrEmpty(AgentDtlResult_ORG.wRelation) || !String.IsNullOrEmpty(AgentDtlResult_ORG.wRelativeName) || !String.IsNullOrEmpty(AgentDtlResult_ORG.wRelativeDepartment);
                if (_relation != _relation_ORG) {
                    _agentChangedField.Add(new AgentUpdateInfoViewModel {
                        Type = Lang.txtOther,
                        ObjectName = Lang.txtRelativesEmployedBySuncityGroup,
                        Action = "EDIT",
                        OldVaue = _relation_ORG ? Lang.txtStatusYes : Lang.txtStatusNo,
                        NewValue = _relation ? Lang.txtStatusYes : Lang.txtStatusNo,
                        OrderNum = _orderNumRelation,
                    });
                }

                List<long?> _SensitiveDataTypeList = new List<long?>() { 4, 5, 9, 24, 25, 40, 41, 73, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 133 };

                List<long?> _AuthSensitiveDataTypeList = new List<long?>() { 20, 73, 74, 75, 76, 77, 78 };
                if (_agentChangedField.Any(item => _SensitiveDataTypeList.Contains(item.OrderNum))
                     || (_agentChangedField.Any(item => _AuthSensitiveDataTypeList.Contains(item.OrderNum)) && AgentDtlResult.wType == "AUTH")) {
                    __isSensitiveAltered = true;
                    __sensitiveDataChangedFieldStr = JsonConvert.SerializeObject(_agentChangedField);
                } else {
                    __isSensitiveAltered = false;
                }

                CreatePopup(typeof(View.Popup.PopupAgentDtlLogChangeView), ViewModelCode.AGENTLOGCHANGEDTL, new ModelBase() { bData = _agentChangedField.OrderBy(q => q.OrderNum).ToList() }, true);
            } else if (pActionType == "SEARCH_SECRET") {
                IsShowTel = true;
                UcTelVM.IsShowTel = true;
                UcTelInputVM.IsShowTel = true;
            } else if (pActionType == "MTB_SMS") {

                IsShowMTBTel = true;
                VisEditMTBSMS = Visibility.Visible;
            }
            //else if (pParam is EditAgentMessage) {
            //    Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //        pLibraryName = typeof(AgentDtlView).Module.Name,
            //        pNamespace = typeof(AgentDtlView).FullName,
            //        pMenuFunctionCd = "AGENTDTL",
            //        pParentTypeKey = TypeKey,
            //        pParam = pParam
            //    });
            //}
        }

        private void Cal_UsrSMSTel_ByUser() {
            var _GroupQuery = from p in UcTelVM.TelData
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode
                              };

            foreach (var item in UsrSMSTel_ByUser.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode).Any()) {
                    UsrSMSTel_ByUser.Remove(item);
                }
            }

            var _properties = typeof(SMSTelModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(SMSTelModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(SMSTelModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(SMSTelModel).GetProperty("wCountryCode");
            foreach (var item in UcTelVM.TelData) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_DisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Add(new SMSTelModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        SMS_GRP_ACCOUNT = item.SMS_GRP_ACCOUNT,
                        SMS_GRP_AGENTUPD = item.SMS_GRP_AGENTUPD,
                        SMS_GRP_COMMISSION = item.SMS_GRP_COMMISSION,
                        SMS_GRP_BOOKING = item.SMS_GRP_BOOKING,
                        SMS_GRP_EXPENSE = item.SMS_GRP_EXPENSE,
                        SMS_GRP_IOU = item.SMS_GRP_IOU,
                        SMS_GRP_OTHER = item.SMS_GRP_OTHER,
                        SMS_GRP_ROLLING = item.SMS_GRP_ROLLING,
                        SMS_GRP_STORE = item.SMS_GRP_STORE,
                        SMS_GRP_MTHINT = item.SMS_GRP_MTHINT,
                        SMS_GRP_TELEBET = item.SMS_GRP_TELEBET,
                        SMS_GRP_PROMO = item.SMS_GRP_PROMO
                    });
                }
                foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_"))) {
                    var _query = UsrSMSTel_ByUser.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode);
                    char _itemvalue = prop.GetValue(item);
                    if (_query.Any()) {
                        if (_itemvalue == 'T') {
                            UsrSMSTel_ByUser.Remove(_query.FirstOrDefault());
                        }
                    } else if (_itemvalue == 'A') {
                        UsrSMSTel_ByUser.Add(new GetUsrSMSTel_ByUserResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wStatus = 'A' });
                    }
                }

            }
            foreach (SMSTelModel item in UsrSMSTel_ByUser_Display.ToList()) {
                var _RemoveDisplayData = UcTelVM.TelData.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode);
                if (!_RemoveDisplayData.Any()) {
                    UsrSMSTel_ByUser_Display.Remove(item);
                }
            }
        }

        private void Cal_MTBUsrSMSTel_ByAgentCodeIn() {
            var _GroupQuery = from p in MTBTelData
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode, p.wSeq } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode,
                                  wSeq = g.Key.wSeq
                              };

            foreach (var item in UsrMTBSMSTel_ByAgentCodeIn.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode && q.wSeq == item.wSeq).Any()) {
                    UsrMTBSMSTel_ByAgentCodeIn.Remove(item);
                }
            }



            var _properties = typeof(MTBTelInputModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(MTBTelInputModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(MTBTelInputModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(MTBTelInputModel).GetProperty("wCountryCode");
            PropertyInfo _propInfo_wSeq = typeof(MTBTelInputModel).GetProperty("wSeq");
            PropertyInfo _propInfo_wSMSGrpDisplay = typeof(MTBTelInputModel).GetProperty("wSMSGrpDisplay");
            foreach (var item in MTBTelData) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                int _wSeq = _propInfo_wSeq.GetValue(item);

                string SMSGrp = _propInfo_wSMSGrpDisplay.GetValue(item);
                var _DisplayData = UsrMTBSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode && q.wSeq == item.wSeq);
                if (!_DisplayData.Any()) {
                    UsrMTBSMSTel_ByAgentCodeIn_Display.Add(new MTBTelInputModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        wSeq = item.wSeq,
                        wSMSGrpDisplay = SMSGrp,
                    });
                }

                UsrMTBSMSTel_ByAgentCodeIn.Add(new GetUsrSMSTel_ByAgentCodeInResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = SMSGrp, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wSeq = _wSeq, wStatus = 'A' });


                /*    foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_MTB"))) {
                        var _query = UsrMTBSMSTel_ByAgentCodeIn.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode && q.wSeq == _wSeq);
                        char _itemvalue = prop.GetValue(item);
                        if (_query.Any()) {
                            if (_itemvalue == 'T') {
                                UsrMTBSMSTel_ByAgentCodeIn.Remove(_query.FirstOrDefault());
                            }
                        } else if (_itemvalue == 'A') {
                            UsrMTBSMSTel_ByAgentCodeIn.Add(new GetUsrSMSTel_ByAgentCodeInResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wSeq = _wSeq, wStatus = 'A' });
                        }
                    }*/

            }
            foreach (MTBTelInputModel item in UsrMTBSMSTel_ByAgentCodeIn_Display.ToList()) {
                var _RemoveDisplayData = MTBTelData.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode && q.wSeq == item.wSeq);
                if (!_RemoveDisplayData.Any()) {
                    UsrMTBSMSTel_ByAgentCodeIn_Display.Remove(item);
                }
            }
        }


        private void Cal_UsrSMSTel_ByAgentCodeIn() {
            var _GroupQuery = from p in UcTelInputVM.InputDataList
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode, p.wSeq } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode,
                                  wSeq = g.Key.wSeq
                              };

            foreach (var item in UsrSMSTel_ByAgentCodeIn.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode && q.wSeq == item.wSeq).Any()) {
                    UsrSMSTel_ByAgentCodeIn.Remove(item);
                }
            }



            var _properties = typeof(UcTelInputModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(UcTelInputModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(UcTelInputModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(UcTelInputModel).GetProperty("wCountryCode");
            PropertyInfo _propInfo_wSeq = typeof(UcTelInputModel).GetProperty("wSeq");
            foreach (var item in UcTelInputVM.InputDataList) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                int _wSeq = _propInfo_wSeq.GetValue(item);
                var _DisplayData = UsrSMSTel_ByAgentCodeIn_Display.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode && q.wSeq == item.wSeq);
                if (!_DisplayData.Any()) {
                    UsrSMSTel_ByAgentCodeIn_Display.Add(new UcTelInputModel() {
                        wTel = item.wTel,
                        wDialCode = item.wDialCode,
                        wCountryCode = item.wCountryCode,
                        TEL_GRP_TEL = item.TEL_GRP_TEL,
                        TEL_GRP_APP = item.TEL_GRP_APP,
                        TEL_GRP_OTHERS = item.TEL_GRP_OTHERS,
                        wSeq = item.wSeq,
                    });
                }
                foreach (var prop in _properties.Where(q => q.Name.Contains("TEL_GRP_"))) {
                    var _query = UsrSMSTel_ByAgentCodeIn.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode && q.wSeq == _wSeq);
                    char _itemvalue = prop.GetValue(item);
                    if (_query.Any()) {
                        if (_itemvalue == 'T') {
                            UsrSMSTel_ByAgentCodeIn.Remove(_query.FirstOrDefault());
                        }
                    } else if (_itemvalue == 'A') {
                        UsrSMSTel_ByAgentCodeIn.Add(new GetUsrSMSTel_ByAgentCodeInResult() { wAgentCodeIn = AgentDtlResult.wAgentCodeIn, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = AgentDtlResult.wType, wCountryCode = _wCountryCode, wSeq = _wSeq, wStatus = 'A' });
                    }
                }

            }
            foreach (UcTelInputModel item in UsrSMSTel_ByAgentCodeIn_Display.ToList()) {
                var _RemoveDisplayData = UcTelInputVM.InputDataList.Where(q => q.wTel == item.wTel && q.wDialCode == item.wDialCode && q.wSeq == item.wSeq);
                if (!_RemoveDisplayData.Any()) {
                    UsrSMSTel_ByAgentCodeIn_Display.Remove(item);
                }
            }
        }

        private async void CheckAgentCardExist(string pAgentCodeIn) {
            GetAgentCardInfoListRp _agentCardInfoListRp = await _repository.GetAgentCardInfoList(new GetAgentCardInfoListRt() {
                pAgentCodeIn = pAgentCodeIn,
                pCardCodeIn = "",
                pYear = "",
                pMonth = "",
                bSort = "",
                bPageNum = 1,
                bPageSize = 1
            });
            if (_agentCardInfoListRp.wLst.Count() == 0)
                ChangeCreateBTMCardVisibility = Visibility.Visible;
            else
                ChangeCreateBTMCardVisibility = Visibility.Collapsed;
        }

        private void CreatePopup_AgentSummary(string pAgentCodeIn) {
            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                pNamespace = "RollsMary.Agent.View.AgentSummaryMainView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,

                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });

        }

        private void CreatePopup_AgentContract() {
            ModelBase _param = new CRMUploadFileModel() {
                wRefRID = AgentDtlResult.RowID.ToString(),
                wCategory = "",
                wRefTable = "mAgent",
                wType = "",
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.AGENTDTL
            };
            CreatePopup(typeof(RollsMary.Base.View.Popup.PopupCRMUploadFileView), ViewModelCode.AGENTDTL, _param, true, ActionType.INSERT);

        }

        private void Fill_SMSTel() {
            // Add back to wTelSMS

            var _properties = typeof(SMSTelModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(SMSTelModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(SMSTelModel).GetProperty("wTel");

            AgentDtlResult.wTelSMS = AgentDtlResult.wTelSMS_IOU = AgentDtlResult.wTelSMS_Roll = AgentDtlResult.wTelSMS_Exp = "";

            foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_"))) {
                foreach (var item in UsrSMSTel_ByUser.Where(q => q.RecordState != "D" && q.wSMSGrp == prop.Name)) {
                    switch (prop.Name) {
                        case "SMS_GRP_ACCOUNT":
                        case "SMS_GRP_AGENTUPD":
                        case "SMS_GRP_COMMISSION":
                        case "SMS_GRP_OTHER":
                        case "SMS_GRP_PROMO":
                        case "SMS_GRP_STORE":
                        case "SMS_GRP_MTHINT":
                        case "SMS_GRP_TELEBET":
                            if (!AgentDtlResult.wTelSMS.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS = AgentDtlResult.wTelSMS + (AgentDtlResult.wTelSMS.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_IOU":
                            if (!AgentDtlResult.wTelSMS_IOU.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_IOU = AgentDtlResult.wTelSMS_IOU + (AgentDtlResult.wTelSMS_IOU.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_ROLLING":
                            if (!AgentDtlResult.wTelSMS_Roll.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_Roll = AgentDtlResult.wTelSMS_Roll + (AgentDtlResult.wTelSMS_Roll.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;

                        case "SMS_GRP_BOOKING":
                        case "SMS_GRP_EXPENSE":
                            if (!AgentDtlResult.wTelSMS_Exp.Contains(item.wDialCode + item.wTel)) {
                                AgentDtlResult.wTelSMS_Exp = AgentDtlResult.wTelSMS_Exp + (AgentDtlResult.wTelSMS_Exp.Length > 0 ? "," : "") + "+" + item.wDialCode + item.wTel;
                            }
                            break;
                    }
                }
            }
        }

        private void ClearData() {
            AgentJunketSalesList = new ObservableCollection<GetAgentJunketSalesResult>();
            AgentJunketList = new ObservableCollection<GetAgentJunketResult>();
            AgentRemarkHisList = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>();

            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }
            if (UcPhotoVM2 != null) {
                UcPhotoVM2.ClearPhoto();
            }
            if (UcPhotoVM3 != null) {
                UcPhotoVM3.ClearPhoto();
            }
            if (UcPhotoVM4 != null) {
                UcPhotoVM4.ClearPhoto();
            }
            if (UcPhotoVM5 != null) {
                UcPhotoVM5.ClearPhoto();
            }
            if (UcPhotoVM6 != null) {
                UcPhotoVM6.ClearPhoto();
            }

            if (UcNationVM != null) {
                //UcNationVM.EnteredCountry.PropertyChanged -= UcNationVMCountry_PropertyChanged;
                UcNationVM.Cleanup();
            }

            AgentNation = string.Empty;

            RaisePropertyChanged("VisAgentJunket");
            RaisePropertyChanged("VisRemarkHis");

        }

        private void OnGenWebPasswordCommand() {
            if (!__IsGenWebPassword) {
                __wWebPassword = GenAgentWebPassword();
                __IsGenWebPassword = true;
            }
            Run_Base_Command(CommandLst.SaveCommand);
        }

        public string GenAgentWebPassword() {
            // Generate agent web password.
            int _rndInt;
            string _wWebPassword = "";
            Random _rnd1 = new Random(Environment.TickCount);
            _rndInt = _rnd1.Next(100000, 999999);
            // Action Code
            _wWebPassword = _rndInt.ToString();
            return _wWebPassword;
        }

        private void SetIsEnabledAgentWithJDLineGrp(bool _isEnabled) {
            IsEnabledBasicInfoA = _isEnabled;
            IsEnabledBasicInfoB = _isEnabled;
            IsEnabledAccountType = _isEnabled;
            IsEnabledContactMethod = _isEnabled;
            IsEnabledVisBasicInfoC = _isEnabled;
            IsEnabledForAgent = _isEnabled;
            IsEnabledSMS_Remark = _isEnabled;
            IsEnabledQQ = _isEnabled;
            IsEnabledOtherB = _isEnabled;
            IsEnabledOtherE = _isEnabled;
            IsEnabledOtherF = _isEnabled;
            IsEnabledOtherG = _isEnabled;
            IsEnabledEffectYearMth = _isEnabled;
            IsEnabledUcPhotoVM1 = _isEnabled;
            IsEnabledUcPhotoVM2 = _isEnabled;
            IsEnabledUcPhotoVM4 = _isEnabled;
            IsEnabledOtherPanel = _isEnabled;
        }

        private void SetIsEnabledAuthWithJDLineGrp(bool _isEnabled) {
            IsEnabledBasicInfoA = _isEnabled;
            IsEnabledBasicInfoB = _isEnabled;
            IsEnabledAccountType = _isEnabled;
            IsEnabledWrittenLang = _isEnabled;
            IsEnabledContactMethod = _isEnabled;
            IsEnabledVisBasicInfoC = _isEnabled;
            IsEnabledIntroducerStaff = _isEnabled;
            IsEnabledEmail = _isEnabled;
            IsEnabledSMS_Remark = _isEnabled;
            IsEnabledQQ = _isEnabled;
            IsEnabledWeChat = _isEnabled;
            IsEnabledOtherB = _isEnabled;
            IsEnabledOtherC = _isEnabled;
            IsEnabledOtherD = _isEnabled;
            IsEnabledOtherE = _isEnabled;
            IsEnabledOtherF = _isEnabled;
            IsEnabledRelEmpBySunGroup = _isEnabled;
            IsEnabledEffectYearMth = _isEnabled;
            IsEnabledUcPhotoVM1 = _isEnabled;
            IsEnabledUcPhotoVM2 = _isEnabled;
            IsEnabledUcPhotoVM6 = _isEnabled;
            IsEnabledUcPhotoVM4 = _isEnabled;
            IsEnabledOtherPanel = _isEnabled;
        }

        private void SetIsEnabledAllWithJDLineGrp(bool _isEnabled) {
            IsEnabledBasicInfoA = _isEnabled;
            IsEnabledBasicInfoB = _isEnabled;
            IsEnabledAccountType = _isEnabled;
            IsEnabledWrittenLang = _isEnabled;
            IsEnabledContactMethod = _isEnabled;
            IsEnabledVisBasicInfoC = _isEnabled;
            IsEnabledForAgent = _isEnabled;
            IsEnabledIntroducerStaff = _isEnabled;
            IsEnabledEmail = _isEnabled;
            IsEnabledSMS_Remark = _isEnabled;
            IsEnabledQQ = _isEnabled;
            IsEnabledWeChat = _isEnabled;
            IsEnabledOtherB = _isEnabled;
            IsEnabledOtherC = _isEnabled;
            IsEnabledOtherD = _isEnabled;
            IsEnabledOtherE = _isEnabled;
            IsEnabledOtherF = _isEnabled;
            IsEnabledRelEmpBySunGroup = _isEnabled;
            IsEnabledOtherG = _isEnabled;
            IsEnabledEffectYearMth = _isEnabled;
            IsEnabledUcPhotoVM1 = _isEnabled;
            IsEnabledUcPhotoVM2 = _isEnabled;
            IsEnabledUcPhotoVM4 = _isEnabled;
            IsEnabledUcPhotoVM6 = _isEnabled;
            IsEnabledOtherPanel = _isEnabled;

        }




        private bool CheckDataModified(object org, object cur) {
            foreach (var p in org.GetType().GetProperties().Where(x => x.Name != "wStatus" && x.Name != "wTelSMS")) {
                if (!object.Equals(p.GetValue(org), p.GetValue(cur))) {
                    return true;
                }
            }
            return false;
        }

        private void CheckAdminAction() {
            RaisePropertyChanged("AdminAction");
            if (AdminAction == "#" + _adminActionCode + "#") {
                IsSendSMS = !IsSendSMS;
                _wIsEnableUcTelTab = 'A';
                UcTelVM.IsEnabledCRMSMS = true;
                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                    _rec.wIsEnable = 'A';
                }

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                    _rec.wIsEnable = 'A';
                }

                foreach (GetUsrSMSGroupSetResult _rec in UcTelVM.SMSData) {
                    _rec.wIsEnable = 'A';
                }

                foreach (GetUsrSMSGroupSetResult _rec in UcTelVM.AppData) {
                    _rec.wIsEnable = 'A';
                }
            }
        }



        private void UcTelVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SetCheckAll") {

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSCRMData) {
                    _rec.wStatus = UcTelVM.SetCheckAll ? "A" : "T";
                }
            } else if (e.PropertyName == "SetCheckAll2") {

                foreach (GetCRMAgentSMSPreferenceResult _rec in UcTelVM.SMSEXPData) {
                    _rec.wStatus = UcTelVM.SetCheckAll2 ? "A" : "T";
                }

            } else if (e.PropertyName == "SetCheckAll3") {
                foreach (GetUsrSMSGroupSetResult _rec in UcTelVM.SMSData) {
                    _rec.wStatus = UcTelVM.SetCheckAll3 ? 'A' : 'T';
                }

            } else if (e.PropertyName == "SetCheckAll4") {
                foreach (GetUsrSMSGroupSetResult _rec in UcTelVM.AppData) {
                    _rec.wStatus = UcTelVM.SetCheckAll4 ? 'A' : 'T';
                }
            }
        }


        private void OnAgentType_Agent_SelectionChangedCommand() {
            //OP#12731 - 代理,玩家及股東級別
            //if (AgentAccountTypeLst != null && AgentAccountTypeLst.Count() > 0 && !IsShareAgent) {
            //    LoadAgentAccountTypeLst();
            //}
        }

        private void LoadAgentAccountTypeLst() {
            //OP#12731 - 代理,玩家及股東級別
            //if (IsShareAgent) {
            //    AgentAccountTypeLst = Share.Global.OptionLst.AgentAccountTypeLst.ShareOptions;
            //} else {
            //    AgentAccountTypeLst = AgentDtlResult.wAgentType == "AGENT" ? Share.Global.OptionLst.AgentAccountTypeLst.AgentOptions : Share.Global.OptionLst.AgentAccountTypeLst.GamblersOptions;
            //}

            //if (!AgentAccountTypeLst.Any(x => x.Key == AgentDtlResult.wAccountType)) {
            //    AgentDtlResult.wAccountType = string.Empty;
            //}
        }

        private void OnCheckEnData(object obj) {
            TextBox _txtBox = obj as TextBox;
            string _labelName = string.Empty;
            if (_txtBox.Name == "tbFollowByUsrID")
                _labelName = Lang.txtStaffFollowLst;
            if (!String.IsNullOrEmpty(_txtBox.Text)) {
                Regex _reg = new Regex("[\u4e00-\u9fa5]");
                if (_reg.IsMatch(_txtBox.Text)) {
                    ShowMessage(DialogType.Caution, String.Format("{0}{1}", _labelName, Lang.txtMsgInvalidLangInput));
                    _txtBox.Text = string.Empty;
                } else {
                    LoadFollowByUsrName(_txtBox.Text);
                }
            }
        }

        private async void LoadFollowByUsrName(string pUsrId) {
            if (!string.IsNullOrEmpty(pUsrId)) {
                GetFollowUserByUsrIdRp _rp = await _repository.GetFollowUserByUsrId(new GetFollowUserByUsrIdRt() { pUsrId = pUsrId });

                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        FollowByUsrCName = _rp.wLst.Select(s => s.wCName).FirstOrDefault() ?? "";
                    } else {
                        FollowByUsrCName = "";
                    }
                }
            }
        }

        private void SetAgentCreateState() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y" && AgentDtlResult != null && AgentExtResult != null) {
                DateTime _agentCreateCheckStartDateTime;
                if (DateTime.TryParse(SysInfo.GetLoginInfoSysParam("AGENTCREATECHECK_DATE", ""), out _agentCreateCheckStartDateTime)) {
                    //新增的時候用當前時間去判斷，修改的時候用wCreateDate去判斷
                    if ((DateTime.UtcNow.AddHours(8) >= _agentCreateCheckStartDateTime && __isNew) ||
                        (AgentDtlResult.wCreateDate >= _agentCreateCheckStartDateTime && __isNew == false)) {
                        if (__agentType == "AGENT") {
                            VisSpecialCreateAcct = Visibility.Visible;
                            VisIsSpecialCreateQualified = Visibility.Visible;

                            //2018-07-23 OP#20576,會計開戶條件，wType != "AGENT"/修改的時候 不可以修改特批開戶信息
                            if (__isNew) {
                                IsEnabledSpecialCreateAcct = true;
                            } else {
                                int _diffCreateDate = (DateTime.UtcNow.AddHours(8) - AgentDtlResult.wCreateDate).Days;
                                //開戶24小時后，45天內，wIsSpecialCreateQualified = "F"的才可以修改F到I，其他任何情況不可以修改
                                if (_diffCreateDate >= 1 && _diffCreateDate < 45 && AgentExtResult.wIsSpecialCreateQualified == "F") {
                                    IsSpecialCreateQualifiedLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "ISCRT_QUALIFIED" && x.wLang == SysInfo.LANGUAGE && (x.wCode == "I" || x.wCode == "F")).OrderBy(q => q.wSeqNo));
                                    IsEnabledIsSpecialCreateQualified = true;
                                }
                            }
                        }

                    }
                }
            }
        }

        //private async void GetAgentSunAppsAuth(string pAgentCodeIn) {
        //    try {
        //        GetAgentAppsAuthAccessRp _rp = await _repository.GetAgentAppsAuthAccessAsync(new GetAgentAppsAuthAccessRt() { pAgentCodeIn = pAgentCodeIn });
        //        if (_rp.msg == "OK" && _rp.wResult.IndexOf("\"status_code\":", StringComparison.CurrentCultureIgnoreCase) < 0) {
        //            SunAppAuthRight = new ObservableCollection<SunAppAuthRightItem>(JsonConvert.DeserializeObject<List<SunAppAuthRightItem>>(_rp.wResult));
        //            if (pAgentCodeIn == "0") {
        //                SunAppAuthRight.ToList().ForEach(p => p.IsSelected = false);
        //            }
        //        }
        //    } catch (System.Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
        //        throw new Exception(_ex.Message);
        //    }
        //}


        //private async void SetAgentAppsNewAuthAccess(string pAgentCodeIn) {
        //    try {
        //        string _updatedPermissionNames = "[";
        //        SetAgentAppsAuthAccessRt _pRt = new SetAgentAppsAuthAccessRt();
        //        _pRt.pAgentCodeIn = pAgentCodeIn;
        //        if (SunAppAuthRight != null) {
        //            foreach (SunAppAuthRightItem item in SunAppAuthRight) {
        //                if (item.IsSelected) {
        //                    _updatedPermissionNames += "\"";
        //                    _updatedPermissionNames += item.Code;
        //                    _updatedPermissionNames += "\",";
        //                } else {
        //                    continue;
        //                }
        //            }

        //            _updatedPermissionNames = _updatedPermissionNames.Remove(_updatedPermissionNames.Length - 1, 1) + "]";
        //        }
        //        _pRt.pPermissionNames = _updatedPermissionNames;

        //        SetAgentAppsAuthAccessRp _rp = await _repository.SetAgentAppsAuthAccessAsync(_pRt);

        //        //if (_rp.msg == "OK" && _rp.wResult.IndexOf("\"status_code\":", StringComparison.CurrentCultureIgnoreCase) > 0) {
        //        //    SunAppAuthRightResult _sunAppAuthRightResult = JsonConvert.DeserializeObject<SunAppAuthRightResult>(_rp.wResult);
        //        //    if (_sunAppAuthRightResult != null) {
        //        //        int _statusCode = _sunAppAuthRightResult.wStatusCode;
        //        //        string _message = _sunAppAuthRightResult.wMessage;
        //        //        if (_statusCode == 200) {
        //        //            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
        //        //        } else {
        //        //            ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _message);
        //        //        }
        //        //    }
        //        //} else {
        //        //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
        //        //}
        //    } catch (System.Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
        //        throw new Exception(_ex.Message);
        //    }

        //}
        //2020-03-10 OP#37134，新增黑名單提示
        private bool LoadBlackListInfoByMatchKey(int pCompNo, string pLogType, string pAgentFromDB, long? pCustomerRID, string pAgentName, string pAgentIDNo, DateTime? pAgentBirthDate) {
            _IsMatchBlackList = false;
            var checkRet = _agenBlackListtCheckList.Where(s => s.pAgentName == pAgentName && s.pAgentIDNo == pAgentIDNo && s.pAgentBirthDate == pAgentBirthDate).FirstOrDefault();
            if (checkRet != null) {
                if (checkRet.IsCheck) {
                    PopupAgentBlackLstView pav = new PopupAgentBlackLstView(new PopupAgentBlackLstViewModel() {
                        Title = Lang.msgBlackNotice,
                        AgentBlackList = (List<BlackListItem>)checkRet.CheckResult
                    });
                    ((PopupAgentBlackLstViewModel)pav.DataContext).ParentWindow = pav;
                    pav.ShowDialog();
                    _IsMatchBlackList = true;
                }
            } else {
                var _rp = _repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = new BlackListCheckModel[] { new BlackListCheckModel { LogType = pLogType, AgentCodeIn = "", CustFromDB = pAgentFromDB, CustomerRID = pCustomerRID, CustIDNo = pAgentIDNo, CustName = pAgentName, CustBirthDate = pAgentBirthDate } } });
                if (_rp.msg == "OK") {
                    List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        string _blackCName = Lang.txtAgentBlackCName;
                        foreach (var item in _rp.wLst) {
                            string _blackBirthDate = "";
                            if (item.BirthDate != null) {
                                _blackBirthDate = ((DateTime)item.BirthDate).ToString(ConstantString.STR_DATE);
                            }
                            //string _blackListLogCondition = "";
                            //_blackListLogCondition = string.IsNullOrWhiteSpace(item.LogCondition) ? "" : RollsMary.Share.Global.OptionLst.LogConditionOptLst.Options.Where(w => w.Key == item.LogCondition).FirstOrDefault()?.Title;
                            string _blackListType = "";
                            _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                            //獲取圖片
                            BitmapImage _image = null;
                            if (item.PhotoData != null) {
                                wBytePhoto = item.PhotoData.ToArray();
                                using (var _ms = new MemoryStream(wBytePhoto)) {
                                    _image = new BitmapImage();
                                    _image.BeginInit();
                                    _image.CacheOption = BitmapCacheOption.OnLoad; // here
                                    _image.StreamSource = _ms;
                                    _image.EndInit();
                                }
                            }
                            _BlackListItem.Add(new BlackListItem() {
                                BlackListRID = item.BlackListRID,
                                BlackListName = item.BlackListName,
                                BlackListType = _blackListType,
                                BlackListCompName = item.BlackListCompName,
                                IDNo = item.IDNo,
                                IDTypeName = item.IDTypeName,
                                BirthDate = item.BirthDate,
                                IsMatchBirthDate = item.IsMatchBirthDate,
                                IsMatchIDNo = item.IsMatchIDNo,
                                IsMatchName = item.IsMatchName,
                                Remark = item.Remark,
                                Photo = _image,
                                PhotoGuid = item.PhotoUUID
                            });
                        }

                        PopupAgentBlackLstView pav = new PopupAgentBlackLstView(new PopupAgentBlackLstViewModel() {
                            Title = Lang.txtBalckLst,
                            AgentBlackList = _BlackListItem
                        });
                        ((PopupAgentBlackLstViewModel)pav.DataContext).ParentWindow = pav;
                        _IsMatchBlackList = true;
                        pav.ShowDialog();
                    }

                    AddCheckBlackList(pAgentName, pAgentIDNo, pAgentBirthDate, _IsMatchBlackList, _BlackListItem);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    return false;
                }
            }
            if (_IsMatchBlackList) {
                AgentDtlResult.wCName = null;
                AgentDtlResult.wIDNo = null;
                AgentDtlResult.wBirthDate = null;
            }
            return _IsMatchBlackList;
        }

        private void AddCheckBlackList(string pAgentName, string pAgentIDNo, DateTime? pAgentBirthDate, bool pIsBlackLst, List<BlackListItem> pCheckResult) {
            AgentBlackListCheckModel _item = _agenBlackListtCheckList.Where(s => s.pAgentName == pAgentName && s.pAgentIDNo == pAgentIDNo && s.pAgentBirthDate == pAgentBirthDate).FirstOrDefault();
            if (_item != null) {
                _agenBlackListtCheckList.Remove(_item);
            }
            _agenBlackListtCheckList.Add(new AgentBlackListCheckModel() {
                pAgentName = pAgentName,
                pAgentIDNo = pAgentIDNo,
                pAgentBirthDate = pAgentBirthDate,
                IsCheck = pIsBlackLst,
                CheckResult = pCheckResult
            });
        }

        /// <summary>
        /// 是否Check黑名單記錄
        /// </summary>
        /// <param name="pAgentName"></param>
        /// <param name="pAgentIDNo"></param>
        /// <param name="pAgentBirthDate"></param>
        /// <returns></returns>
        private bool CheckBlackListTran(string pAgentName, string pAgentIDNo, DateTime? pAgentBirthDate) {
            var chk = _agenBlackListtCheckList.Where(s => s.pAgentName == pAgentName && s.pAgentIDNo == pAgentIDNo && s.pAgentBirthDate == pAgentBirthDate).FirstOrDefault();
            if (chk != null && !chk.IsCheck) {
                return true;
            }

            return false;
        }

        public List<AgentUpdateInfoViewModel> CompareTwoModel(object _new, object _old, string _resultType) {

            PropertyInfo[] properties = _new.GetType().GetProperties(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance);
            List<AgentUpdateInfoViewModel> _changedField = new List<AgentUpdateInfoViewModel>();
            List<string> _checkBoxList = new List<string>() { "wSmallAmount","wIsManualAgentType","wIsBindingMobileSunApps","wIsNameCardProvided","wExpTerminate","wOverseasVIPExp",
                                                              "wOverseasVIPExp","wRollSMSUnderAgent","wLabelCashSecretPlay","wLabelCreditSecretPlay","wLabelIsFreeMargin","wIsExtGrp",
                                                              "wStoreLock","wStoreNoInt","wNoIVR","wStoreNegative","wInternalUse","wIsActivatePoker","wIsInsurePoker","wIsPokerMNotic","wExcludePokerComm","wIsSupremacy",
                                                              "wStoreOutPeriodLimit","wStoreOutOneTimeLimit","wAu_Comm","wAu_Store","wAu_Store","wAu_IOU","wAuOther","wAu_ALL_Exp_Auth","wAu_Room","wAu_Free_Car",
                                                              "wAu_Charged_Car","wAu_Place_Expense_Cate_F","wAu_Signthe_Bill","wAu_Boat","wAu_Show_Ticket","wAu_Ticket","wAu_Flight","Au_Private_Plane_Booking",
                                                              "wAu_Checkin_Booking","wAu_Visa","wAu_Shopping","wAu_Yacht","wAu_Sun_Trip","wAu_Wallet","wAu_Check_Point","wAuRemark","wFreeHandlingFee","wIsSunAppTransfer","wIsCFTransfer",
                                                              "wExcludeSMSNotice"
            };
            List<string> _dateTypeList = new List<string>() { "wCreateDate", "wShareJoinDate", "wBirthDate", "wTerminateDate", "wPassptExpiry", "wExpireDatetime" };
            bool _isCheckBoxType = false;
            bool _isDateTimeType = false;
            var _agentDtlFieldNameOptLst = Share.Global.OptionLst.AgentDtlFieldNameOptLst.Options;

            foreach (System.Reflection.PropertyInfo item in properties) {
                try {
                    if (_agentDtlFieldNameOptLst.Where(q => q.Key == item.Name).Count() > 0) {
                        _isCheckBoxType = _checkBoxList.Contains(item.Name);
                        _isDateTimeType = _dateTypeList.Contains(item.Name);
                        object _agentDtlResultNew = item.GetValue(_new, null);
                        object _agentDtlResultOld = item.GetValue(_old, null);
                        if (_agentDtlResultNew != null) {
                            if (_agentDtlResultNew.ToString() == "") {
                                _agentDtlResultNew = null;
                            }
                        }
                        if (_agentDtlResultOld != null) {
                            if (_agentDtlResultOld.ToString() == "") {
                                _agentDtlResultOld = null;
                            }
                        }
                        switch (item.Name) {
                            case "wSex":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.SexOptLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.SexOptLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;

                            case "wAgentType":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : AgentTypeList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : AgentTypeList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            case "wLevelType":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : AgentLevelList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : AgentLevelList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            case "wAcctType":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : AgentAcctTypeList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : AgentAcctTypeList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            case "wAppliedBy":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : AgentAppliedByList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : AgentAppliedByList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            case "wLang1":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : AgentLangList.Where(q => q.wLangCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wCName;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : AgentLangList.Where(q => q.wLangCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wCName;
                                break;
                            //case "wAccountType":
                            //    _agentDtlResultNew = AgentAccountTypeLst.Where(q => q.Key == (_agentDtlResultNew.ToString() ?? "")).FirstOrDefault().Title;
                            //    _agentDtlResultOld = AgentAccountTypeLst.Where(q => q.Key == (_agentDtlResultOld.ToString() ?? "")).FirstOrDefault().Title;
                            //    break;
                            case "wWrittenLang":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : WrittenLangList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : WrittenLangList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            case "wContactMethod":
                                List<string> newContactMethodLst = _agentDtlResultNew.ToString().Split(',').ToList();
                                foreach (string newContactMethod in newContactMethodLst) {
                                    _agentDtlResultNew += _agentDtlResultNew == null ? "" : ContactMethodList.Where(q => q.wCode == (newContactMethod)).FirstOrDefault().wTitle + " ";
                                }
                                List<string> oldContactMethodLst = _agentDtlResultOld.ToString().Split(',').ToList();
                                foreach (string oldContactMethod in oldContactMethodLst) {
                                    _agentDtlResultOld += _agentDtlResultOld == null ? "" : ContactMethodList.Where(q => q.wCode == (oldContactMethod)).FirstOrDefault().wTitle + " ";
                                }
                                break;
                            case "wStatus":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.AgentStatusLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.AgentStatusLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;
                            case "wIDType":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.IDTypeOptionLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.IDTypeOptionLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;
                            case "wOverseasArea":
                                if (_agentDtlResultNew != null) {
                                    List<string> _areasListNew = (_agentDtlResultNew.ToString()).Split(',').ToList();
                                    for (int i = 0; i < _areasListNew.Count(); i++) {
                                        if (_areasListNew[i].Contains("OTHERS")) {
                                            OverseasTimesOthers = _areasListNew[i].Replace("OTHERS|", "").Replace("|", "");
                                        } else {
                                            _areasListNew[i] = OverseasAreaList.Where(q => q.wCode == _areasListNew[i]).FirstOrDefault().wTitle;
                                        }
                                    }
                                    _agentDtlResultNew = string.Join(",", _areasListNew);
                                    if (string.IsNullOrEmpty(OverseasTimesOthers)) {
                                        _agentDtlResultNew = _agentDtlResultNew.ToString().Replace("OTHERS|", "").Replace("|", "");
                                    } else {
                                        _agentDtlResultNew = _agentDtlResultNew.ToString().Replace("OTHERS|", "").Replace("|", "").Replace(OverseasTimesOthers, "");
                                    }
                                }
                                if (_agentDtlResultOld != null) {
                                    List<string> _areasListOld = (_agentDtlResultOld.ToString()).Split(',').ToList();
                                    for (int i = 0; i < _areasListOld.Count(); i++) {
                                        if (_areasListOld[i].Contains("OTHERS")) {
                                            OverseasTimesOthers_ORG = _areasListOld[i].Replace("OTHERS|", "").Replace("|", "");
                                        } else {
                                            _areasListOld[i] = OverseasAreaList.Where(q => q.wCode == _areasListOld[i]).FirstOrDefault().wTitle;
                                        }
                                    }
                                    _agentDtlResultOld = string.Join(",", _areasListOld);
                                    if (string.IsNullOrEmpty(OverseasTimesOthers_ORG)) {
                                        _agentDtlResultOld = _agentDtlResultOld.ToString().Replace("OTHERS|", "").Replace("|", "");
                                    } else {
                                        _agentDtlResultOld = _agentDtlResultOld.ToString().Replace("OTHERS|", "").Replace("|", "").Replace(OverseasTimesOthers_ORG, "");
                                    }
                                }
                                if (OverseasTimesOthers_ORG != OverseasTimesOthers) {
                                    _changedField.Add(new AgentUpdateInfoViewModel {
                                        Type = Lang.txtOther,
                                        ObjectName = Lang.txtArea + "(" + Lang.txtRemark + ")",
                                        Action = "EDIT",
                                        OldVaue = OverseasTimesOthers_ORG,
                                        NewValue = OverseasTimesOthers,
                                        OrderNum = _agentDtlFieldNameOptLst.Where(q => q.Key == item.Name).FirstOrDefault().KeyID,
                                    });
                                }
                                break;
                            case "wOverseasFrequency":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : OverseasFrequencyList.Where(q => q.wCode == (_agentDtlResultNew.ToString())).FirstOrDefault().wTitle;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : OverseasFrequencyList.Where(q => q.wCode == (_agentDtlResultOld.ToString())).FirstOrDefault().wTitle;
                                break;
                            //case "wRelation":
                            //    _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.TrueFalseOptLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                            //    _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.TrueFalseOptLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                            //    break;
                            case "wTelebetCurrCode":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : _agentDtlResultNew == null ? "" : CurrCodeSource.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : CurrCodeSource.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;
                            case "wTelbCashType":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.TelbCashTypeLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.TelbCashTypeLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;
                            case "wAuthIdentity":
                                _agentDtlResultNew = _agentDtlResultNew == null ? "" : Share.Global.OptionLst.AuthIdentityLst.Options.Where(q => q.Key == (_agentDtlResultNew.ToString())).FirstOrDefault().Title;
                                _agentDtlResultOld = _agentDtlResultOld == null ? "" : Share.Global.OptionLst.AuthIdentityLst.Options.Where(q => q.Key == (_agentDtlResultOld.ToString())).FirstOrDefault().Title;
                                break;
                            default:
                                break;
                        }
                        if (_isDateTimeType) {
                            _agentDtlResultNew = _agentDtlResultNew == null ? "" : DateTime.Parse(_agentDtlResultNew.ToString()).ToString("yyyy/MM/dd");
                            _agentDtlResultOld = _agentDtlResultOld == null ? "" : DateTime.Parse(_agentDtlResultOld.ToString()).ToString("yyyy/MM/dd");
                        }

                        var _optionList = _agentDtlFieldNameOptLst.Where(q => q.Key == item.Name).FirstOrDefault();
                        if (item.Name == "wProvinceDesc" && _resultType == "AgentDtl") {
                            _optionList = _agentDtlFieldNameOptLst.Where(q => q.Key == item.Name && q.KeyID == 26).FirstOrDefault();
                        } else if (item.Name == "wProvinceDesc" && _resultType == "AgentExt") {
                            _optionList = _agentDtlFieldNameOptLst.Where(q => q.Key == item.Name && q.KeyID == 34).FirstOrDefault();
                        } else {

                        }

                        if (item.Name == "wRelateAgentCodeIn") {
                            _agentDtlResultNew = _agentDtlResultNew == null ? "" : wRelateAgentCodeDisplay;
                            _agentDtlResultOld = _agentDtlResultOld == null ? "" : wRelateAgentCodeDisplay_ORG;
                        }
                        if (item.Name == "wIntroducerCodeIn") {
                            _agentDtlResultNew = _agentDtlResultNew == null ? "" : wIntroducerCodeDisplay;
                            _agentDtlResultOld = _agentDtlResultOld == null ? "" : wIntroducerCodeDisplay_ORG;
                        }
                        if (item.Name == "wIntroducerCodeIn2") {
                            _agentDtlResultNew = _agentDtlResultNew == null ? "" : wIntroducerCodeDisplay2;
                            _agentDtlResultOld = _agentDtlResultOld == null ? "" : wIntroducerCodeDisplay2_ORG;
                        }
                        if (item.Name == "wReferrerProfileRID") {
                            _agentDtlResultNew = _agentDtlResultNew == null ? "" : wReferrerNoDisplay;
                            _agentDtlResultOld = _agentDtlResultOld == null ? "" : wReferrerNoDisplay_ORG;
                        }

                        if (_agentDtlResultNew != null && _agentDtlResultOld == null) {
                            if (_agentDtlResultNew.ToString() != "") {
                                _changedField.Add(new AgentUpdateInfoViewModel {
                                    Type = _optionList.wDescr,
                                    ObjectName = _optionList.Title,
                                    Action = "EDIT",
                                    OldVaue = _isCheckBoxType ? Lang.txtUnChecked : "",
                                    NewValue = _isCheckBoxType ? ((_agentDtlResultNew.ToString() == "Y" || _agentDtlResultNew.ToString() == "True") ? Lang.txtChecked : Lang.txtUnChecked) : _agentDtlResultNew.ToString(),
                                    OrderNum = _optionList.KeyID,
                                });
                            }
                        } else if (_agentDtlResultNew == null && _agentDtlResultOld != null) {
                            if (_agentDtlResultOld.ToString() != "") {
                                _changedField.Add(new AgentUpdateInfoViewModel {
                                    Type = _optionList.wDescr,
                                    ObjectName = _optionList.Title,
                                    Action = "EDIT",
                                    OldVaue = _isCheckBoxType ? ((_agentDtlResultOld.ToString() == "Y" || _agentDtlResultOld.ToString() == "True") ? Lang.txtChecked : Lang.txtUnChecked) : _agentDtlResultOld.ToString(),
                                    NewValue = _isCheckBoxType ? Lang.txtUnChecked : "",
                                    OrderNum = _optionList.KeyID,
                                });
                            }
                        } else if (_agentDtlResultNew != null && _agentDtlResultOld != null) {
                            if (!_agentDtlResultNew.Equals(_agentDtlResultOld)) {
                                _changedField.Add(new AgentUpdateInfoViewModel {
                                    Type = _optionList.wDescr,
                                    ObjectName = _optionList.Title,
                                    Action = "EDIT",
                                    OldVaue = _isCheckBoxType ? ((_agentDtlResultOld.ToString() == "Y" || _agentDtlResultOld.ToString() == "True") ? Lang.txtChecked : Lang.txtUnChecked) : _agentDtlResultOld.ToString(),
                                    NewValue = _isCheckBoxType ? ((_agentDtlResultNew.ToString() == "Y" || _agentDtlResultNew.ToString() == "True") ? Lang.txtChecked : Lang.txtUnChecked) : _agentDtlResultNew.ToString(),
                                    OrderNum = _optionList.KeyID,
                                });
                            }
                        }
                    }
                } catch (System.Exception _ex) {

                }
            }


            return _changedField;
        }


        private void OnDelMTBTelCommand(object item) {
            MTBTelData.Remove(item);
        }
        #endregion Function
    }
}
