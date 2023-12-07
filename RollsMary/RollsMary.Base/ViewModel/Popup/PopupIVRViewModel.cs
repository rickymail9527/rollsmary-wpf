using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.IVRService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Helpers.SerialPort;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupIVRViewModel : ViewModelBase {

        public override void Cleanup() {
            __isRegisteredMessage = false;
            Messenger.Default.Unregister<CiscoStatusMessage>(this, OnCiscoStatusMessage);
            Messenger.Default.Unregister<CiscoDataMessage>(this, OnCiscoDataMessage);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupIVRViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private IVRRepository __IVRrepository = new IVRRepository();
        private string __wToken;
        private bool __InsertedIVR = false;
        private const string __registryExt = "EXT";
        private string __NewIVRPW = "";
        private GetPasswordByToken_QueueResult __tmpData = new GetPasswordByToken_QueueResult();

        private static bool __isRegisteredMessage = false;

        private bool __startedDial = false;
        private bool __startedPINVerify = false;
        private bool __startedPINUpdate = false;
        private bool __startedPINReset = false;
        private bool __startedSFPwdReset = false;

        private bool __NeedForceUpdateIVRPwd_Check = true; //OP#14145, 1月1日密碼認證長度必須為6-10位
        private bool __forceUpdateIVRPwd = false;

        private string __guid = string.Empty;

        private ObservableCollection<GetIOUDialDtlResult> __IOUDtlList = new ObservableCollection<GetIOUDialDtlResult>();
        public ObservableCollection<GetIOUDialDtlResult> IOUDtlList { get { return __IOUDtlList; } set { Set(() => IOUDtlList, ref __IOUDtlList, value); } }


        /// <summary>
        /// Initializes a new instance of the PopupIVRViewModel class.
        /// </summary>
        public PopupIVRViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.IVR;
            ModuleTitle = Lang.txtAuthBy;

            if (!__isRegisteredMessage) {
                __isRegisteredMessage = true;
                Messenger.Default.Register<CiscoStatusMessage>(this, OnCiscoStatusMessage);
                Messenger.Default.Register<CiscoDataMessage>(this, OnCiscoDataMessage);
            }

        }


        public override void Preload() {
            if (!IsEnabledIVRAPPSIP) {
                HideColumns = "8";
            }

            if (SysInfo.CiscoAppIVR != null) {

                GetAgent_ByKeyRp_Base _u = __repository.GetAgent_ByKey(new GetByAgentCodeIn_Base() { pAgentCodeIn = SysInfo.CiscoAppIVR.AgentCodeIn });

                PostIPad3Bo(IPAD3BOType.Post_PasswordAction, new Ipad3Bo_PostAgentPasswordActionModel() {
                    pdevice = LoginInfo.wDevice,
                    pAction = "Q",
                    ptoken = SysInfo.CiscoAppIVR.RequestID.ToString(),
                    pverify_digits = "",
                    wAccountType = _u.wLst.FirstOrDefault().wAccountType,
                    wAgentCode = SysInfo.CiscoAppIVR.AgentCode,
                    wAgentCodeIn = SysInfo.CiscoAppIVR.AgentCodeIn,
                    wCName = _u.wLst.FirstOrDefault().wCName,
                    wLanguage = _u.wLst.FirstOrDefault().wLang1
                });

                SetApiAuthDone(new SetApiAuthDoneRt() { pRequestID = SysInfo.CiscoAppIVR.RequestID, pQueryStr = "User Cancel Request", pIsSuccess = 'N', pGUID = "" });
                SysInfo.CiscoAppIVR = null;
                RaisePropertyChanged("AllowAppIVRAction");
            }


            if (string.IsNullOrEmpty(((Model.ActionByModel)ParamIn).pAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.msgErrIVRAgentNotFound);
                //PopupClose(false);
            }


            if ((SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid))
                || (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid))
                || (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)))
                IVRMethod = "TEL";

            IsIVRQueue = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_USE_IVR_QUEUE" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(IsIVRQueue)) {
                IsIVRQueue = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_USE_IVR_QUEUE" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

            AllowCiscoIVR = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(AllowCiscoIVR)) {
                AllowCiscoIVR = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

            string _appAuth = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_IVR_APP_AUTH" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (_appAuth == "Y") {
                IsAppAuthEnable = Visibility.Visible;
            }

            string _ipad3BOAuth = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_IPAD3BO_APP_AUTH" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (_ipad3BOAuth == "Y" && !string.IsNullOrEmpty(LoginInfo.wDevice)) {
                IsIpad3BOAuthEnable = Visibility.Visible;
            }

            if (IsAppAuthEnable == Visibility.Visible || IsIpad3BOAuthEnable == Visibility.Visible) {
                IsAppiPadAuthEnable = Visibility.Visible;
            }

            if (_ipad3BOAuth == "Y" && !string.IsNullOrEmpty(LoginInfo.wDevice) && SysInfo.DeviceLst.Count > 0) {
                IsVIP3BOAuthEnable = Visibility.Visible;
            }

            string _isUseVirActionVerifyRequest = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_USE_IVR_ACTIONVERIFYREQUEST" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (_isUseVirActionVerifyRequest == "Y") {
                IsIVRActionVerifyRequestEnable = Visibility.Visible;
            }

            //Load Ext
            wExt = LoginInfo.wExt.ToString();

            if (ParamIn != null) {
                IVRType = ((Model.ActionByModel)ParamIn).IVRType;
                __PageAgentCodeIn = ((Model.ActionByModel)ParamIn).pAgentCodeIn;
                __PageUpLvlAgentCodeIn = ((Model.ActionByModel)ParamIn).pUpLvlAgentCodeIn;
                __PageAgentType = ((Model.ActionByModel)ParamIn).pType;
                __PageIsV2 = ((Model.ActionByModel)ParamIn).pIsV2;
                //Case when NO agent lock
                __wToken = string.IsNullOrEmpty(((Model.ActionByModel)ParamIn).pToken) ? System.Guid.NewGuid().ToString() : ((Model.ActionByModel)ParamIn).pToken;

                ParamOut = ParamIn;

                Load_IVRAuthPerson();

                if (IVRType == IVRType.CALL_AGENT || IVRType == IVRType.CALL_AGENT_IOU) {
                    OnSwitchCiscoLive("TEL");
                    if (IVRAuthPersonData.Count == 1) {
                        OnDialCommand(IVRAuthPerson);
                    }
                    wExt = LoginInfo.wExt.ToString();
                }

                switch (IVRType) {
                    case IVRType.FIRST_SET_PWD:
                        AppAuthBtnStr = Lang.btnAppsResetPwd;
                        IsAppAuthEnable = Visibility.Collapsed;

                        Ipad3BOAuthBtnStr = Lang.btnIPAD3BOResetPwd;
                        break;
                    case IVRType.RESET_PWD:
                        AppAuthBtnStr = Lang.btnAppsChangePwd;

                        Ipad3BOAuthBtnStr = Lang.btnIPAD3BOChangePwd;
                        break;
                }
            }
            if (!string.IsNullOrEmpty(IVRAuthPerson.wTel) && !string.IsNullOrEmpty(IVRAuthPerson.wAgentCodeIn)) {
                AllowSFPwdReset = CheckSFPwdReset(IVRAuthPerson.wAgentCodeIn, IVRAuthPerson.wTel);
            }
            base.Preload();
        }

        #region Binding        

        public bool IsCiscoStarted {
            get {
                bool _rtn = false;

                if ((SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoOut.StatusHistory))
                    || (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIOU.StatusHistory))
                    || (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIn.StatusHistory)))
                    _rtn = true;

                return _rtn;
            }
        }

        private string __isIVRQueue = "N";

        public string IsIVRQueue {
            get {
                return __isIVRQueue;
            }
            set {
                Set(() => IsIVRQueue, ref __isIVRQueue, value);
            }
        }

        private string __allowCiscoIVR = "N";

        public string AllowCiscoIVR {
            get { return __allowCiscoIVR; }
            set {
                Set(() => AllowCiscoIVR, ref __allowCiscoIVR, value);
                RaisePropertyChanged("AllowCiscoIVRVerify");
                RaisePropertyChanged("AllowCiscoIVRPINUpdate");
                RaisePropertyChanged("AllowCiscoIVRPINReset");
            }
        }

        private bool _IsTelMask = true;
        public bool IsTelMask {
            get { return _IsTelMask; }
            set { Set(() => IsTelMask, ref _IsTelMask, value); }
        }


        private Visibility __isAppAuthEnable = Visibility.Collapsed;
        public Visibility IsAppAuthEnable {
            get {
                return __isAppAuthEnable;
            }
            set {
                Set(() => IsAppAuthEnable, ref __isAppAuthEnable, value);
            }
        }

        private Visibility __isIpad3BOAuthEnable = Visibility.Collapsed;
        public Visibility IsIpad3BOAuthEnable {
            get {
                return __isIpad3BOAuthEnable;
            }
            set {
                Set(() => IsIpad3BOAuthEnable, ref __isIpad3BOAuthEnable, value);
            }
        }

        private Visibility __isAppiPadAuthEnable = Visibility.Collapsed;
        public Visibility IsAppiPadAuthEnable {
            get {
                return __isAppiPadAuthEnable;
            }
            set {
                Set(() => IsAppiPadAuthEnable, ref __isAppiPadAuthEnable, value);
            }

        }

        private Visibility __isVIP3BOAuthEnable = Visibility.Collapsed;
        public Visibility IsVIP3BOAuthEnable {
            get {
                return __isVIP3BOAuthEnable;
            }
            set {
                Set(() => IsVIP3BOAuthEnable, ref __isVIP3BOAuthEnable, value);
            }
        }

        private Visibility __IsIVRActionVerifyRequestEnable = Visibility.Collapsed;
        public Visibility IsIVRActionVerifyRequestEnable {
            get {
                return __IsIVRActionVerifyRequestEnable;
            }
            set {
                Set(() => IsIVRActionVerifyRequestEnable, ref __IsIVRActionVerifyRequestEnable, value);
            }
        }

        public string AllowCiscoIVRVerify {
            get {
                string _rtn = "N";
                if (AllowCiscoIVR == "Y") {
                    if (IVRType == IVRType.CHECKING_PWD && !__forceUpdateIVRPwd) {
                        _rtn = "Y";
                    }
                }
                return _rtn;
            }
        }

        public string AllowCiscoIVRPINUpdate {
            get {
                string _rtn = "N";
                if (AllowCiscoIVR == "Y") {
                    if (IVRType == IVRType.RESET_PWD) {
                        _rtn = "Y";
                    } else if (IVRType == IVRType.CHECKING_PWD && __forceUpdateIVRPwd) {
                        _rtn = "Y";
                    }
                }
                return _rtn;
            }
        }

        public string AllowCiscoIVRPINReset {
            get { return (AllowCiscoIVR == "Y" && IVRType == IVRType.FIRST_SET_PWD) ? "Y" : "N"; }
        }


        public bool StartedDial { get { return __startedDial; } set { Set(() => StartedDial, ref __startedDial, value); RaisePropertyChanged("AllowIVRAction"); } }
        public bool StartedPINVerify { get { return __startedPINVerify; } set { Set(() => StartedPINVerify, ref __startedPINVerify, value); RaisePropertyChanged("AllowIVRAction"); } }
        public bool StartedPINReset { get { return __startedPINReset; } set { Set(() => StartedPINReset, ref __startedPINReset, value); RaisePropertyChanged("AllowIVRAction"); } }
        public bool StartedSFPwdReset { get { return __startedSFPwdReset; } set { Set(() => StartedSFPwdReset, ref __startedSFPwdReset, value); } }

        public bool AllowIVRAction {
            get {
                bool _rtn = false;

                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    if (SysInfo.CiscoOut.Status == "1200") {
                        _rtn = true;
                    }
                } else if (SysInfo.CiscoIn != null && !String.IsNullOrEmpty(SysInfo.CiscoIn.AgentCodeIn) && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    if (SysInfo.CiscoIn.Status == "1200") {
                        _rtn = true;
                    }
                } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                    if (SysInfo.CiscoIOU.Status == "1200") {
                        _rtn = true;
                    }
                }
                return _rtn && (!StartedPINVerify && !StartedPINReset && !StartedDial);
            }

        }

        public bool AllowAppIVRAction {
            get {
                return SysInfo.CiscoAppIVR == null || SysInfo.CiscoAppIVR.Status == "0007";
            }
        }

        public bool AllowRestartIVRAction {
            get {
                bool _rtn = false;

                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    if (SysInfo.CiscoOut.Status != "1000") {
                        _rtn = true;
                    }
                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    if (SysInfo.CiscoIn.Status != "1000") {
                        _rtn = true;
                    }
                } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                    if (SysInfo.CiscoIOU.Status != "1000") {
                        _rtn = true;
                    }
                }

                return _rtn;
            }
        }

        public bool AllowSFPwdResetAction {
            get {
                return (AllowIVRAction && AllowSFPwdReset);
            }
        }

        private bool __AllowSFPwdReset = false;
        public bool AllowSFPwdReset {
            get {
                return __AllowSFPwdReset;
            }
            set {
                Set(() => AllowSFPwdReset, ref __AllowSFPwdReset, value);
                RaisePropertyChanged("AllowSFPwdResetAction");
            }
        }

        public string CurrentProcessingCiscoInfo {
            get {
                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    __guid = SysInfo.CiscoOut.Guid;//綜合理財動作需要用到wGuid
                    return (string.IsNullOrEmpty(SysInfo.CiscoOut.AgentName) ? "" : (SysInfo.CiscoOut.AgentCode + "(" + SysInfo.CiscoOut.AgentName + "), "))
                               + Lang.txtCiscoExt + ": " + SysInfo.CiscoOut.TelExt + "(" + SysInfo.CiscoOut.Guid + ")";
                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    __guid = SysInfo.CiscoIn.Guid;//綜合理財動作需要用到wGuid
                    if (string.IsNullOrEmpty(SysInfo.CiscoIn.AgentCode)) {
                        if (IVRAuthPerson != null)
                            return (string.IsNullOrEmpty(IVRAuthPerson.wCName) ? "" : (IVRAuthPerson.wAgentCode + "(" + IVRAuthPerson.wCName + "), "))
                                + Lang.txtCiscoExt + ": " + SysInfo.CiscoIn.TelExt + "(" + SysInfo.CiscoIn.Guid + ")";
                        else
                            return "";
                    } else {
                        return (string.IsNullOrEmpty(SysInfo.CiscoIn.AgentName) ? "" : (SysInfo.CiscoIn.AgentCode + "(" + SysInfo.CiscoIn.AgentName + "), "))
                               + Lang.txtCiscoExt + ": " + SysInfo.CiscoIn.TelExt + "(" + SysInfo.CiscoIn.Guid + ")";
                    }
                } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                    __guid = SysInfo.CiscoIOU.Guid;//綜合理財動作需要用到wGuid
                    return (string.IsNullOrEmpty(SysInfo.CiscoIOU.AgentName) ? "" : (SysInfo.CiscoIOU.AgentCode + "(" + SysInfo.CiscoIOU.AgentName + "), "))
                           + Lang.txtCiscoExt + ": " + SysInfo.CiscoIOU.TelExt + "(" + SysInfo.CiscoIOU.Guid + ")";
                } else
                    return "";
            }
        }

        private IVRType __IVRType = IVRType.CHECKING_PWD;

        public IVRType IVRType {
            get { return __IVRType; }
            set {
                Set(() => IVRType, ref __IVRType, value);
                RaisePropertyChanged("VisByPass");
                RaisePropertyChanged("VisResetPWD");
                RaisePropertyChanged("VisAuthLst");

                RaisePropertyChanged("AllowCiscoIVRVerify");
                RaisePropertyChanged("AllowCiscoIVRPINUpdate");
                RaisePropertyChanged("AllowCiscoIVRPINReset");
            }
        }

        private string __IVRMethod = "LIVE";

        public string IVRMethod {
            get { return __IVRMethod; }
            set {
                Set(() => IVRMethod, ref __IVRMethod, value);
                if (IVRAuthPersonData != null) {
                    foreach (GetIVRAuthPersonResult _d in IVRAuthPersonData) {
                        _d.wIVRMethod = value;
                    }
                }

                RaisePropertyChanged("VisLivePWD");
                RaisePropertyChanged("VisIVR");
                RaisePropertyChanged("VisDial");
            }
        }

        private string __txtCheckIVRAuth = Lang.txtCheckIVRAuth;
        public string txtCheckIVRAuth { get { return __txtCheckIVRAuth; } set { Set(() => txtCheckIVRAuth, ref __txtCheckIVRAuth, value); } }

        private ObservableCollection<GetIVRAuthPersonResult> __IVRAuthPersonData;
        public ObservableCollection<GetIVRAuthPersonResult> IVRAuthPersonData { get { return __IVRAuthPersonData; } set { Set(() => IVRAuthPersonData, ref __IVRAuthPersonData, value); } }

        private GetIVRAuthPersonResult __IVRAuthPerson;

        public GetIVRAuthPersonResult IVRAuthPerson {
            get { return __IVRAuthPerson; }
            set {
                Set(() => IVRAuthPerson, ref __IVRAuthPerson, value);

                __forceUpdateIVRPwd = false;
                if (IVRAuthPerson != null) {
                    txtCheckIVRAuth = Lang.txtCheckIVRAuth + " " + IVRAuthPerson.wCName + "(" + new Share.Helper.Converters.OptionConverter().Convert(IVRAuthPerson.wType, null, Share.Global.OptionLst.AgentTypeOptLst.Options, null) + ")";
                    wIVRLang = IVRAuthPerson.wLang1;

                    // if Password format not correct (length must > 5 and < 11)
                    if (IVRType == IVRType.CHECKING_PWD && __NeedForceUpdateIVRPwd_Check == true) {
                        if (NeedCheck_IVRPWD_And_NotMatch() == true) {
                            __forceUpdateIVRPwd = true;
                        }
                    }

                    if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                        IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoOut.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoOut.Status, wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
                        SysInfo.CiscoOut.IsPassReset = __forceUpdateIVRPwd;
                    } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                        IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIn.Guid, wInOutType = CiscoInOutType.In, wStatusCode = SysInfo.CiscoIn.Status, wAgentCodeIn = SysInfo.CiscoIn.AgentCodeIn };
                        SysInfo.CiscoIn.IsPassReset = __forceUpdateIVRPwd;
                    } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                        IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIOU.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoIOU.Status, wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };
                        SysInfo.CiscoIOU.IsPassReset = __forceUpdateIVRPwd;
                    }


                } else {
                    txtCheckIVRAuth = Lang.txtCheckIVRAuth;
                    wIVRLang = "";
                }

                if (IVRAuthPersonData != null) {
                    for (int i = 0; i < IVRAuthPersonData.Count(); i++) {
                        IVRAuthPersonData[i].wIsCurrAuthPerson = false;
                    }

                    if (IVRAuthPerson != null && IVRAuthPersonData.Contains(IVRAuthPerson))
                        IVRAuthPersonData[IVRAuthPersonData.IndexOf(IVRAuthPerson)].wIsCurrAuthPerson = true;

                    RaisePropertyChanged("IVRAuthPersonData");
                }

                RaisePropertyChanged("CurrentProcessingCiscoInfo");
                if (__NeedForceUpdateIVRPwd_Check == true) {
                    RaisePropertyChanged("AllowCiscoIVRVerify");
                    RaisePropertyChanged("AllowCiscoIVRPINUpdate");
                }
            }
        }

        public Visibility VisByPass { get { return __IVRType == IVRType.CHECKING_PWD ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisResetPWD { get { return __IVRType == IVRType.RESET_PWD ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility VisAuthLst {
            get {
                //return (__IVRType == IVRType.CHECKING_PWD || AllowCiscoIVR == "Y") ? Visibility.Visible : Visibility.Collapsed;
                return Visibility.Visible;
            }
        }

        public Visibility VisLivePWD { get { return IVRMethod == "LIVE" ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisIVR { get { return IVRMethod == "TEL" ? Visibility.Visible : Visibility.Collapsed; } }

        private bool __IsEdit = false;

        public bool IsEdit {
            get { return __IsEdit; }
            set {
                Set(() => IsEdit, ref __IsEdit, value);

                txtInfo = IsEdit ? Lang.txtMsgInfoPlsInput + Lang.wExt : Lang.txtInfoWaitingIVRAuth;

                if (IsEdit) {
                    __InsertedIVR = false;
                }
            }
        }

        private bool __IsEnableEdit = true;
        public bool IsEnableEdit { get { return __IsEnableEdit; } set { Set(() => IsEnableEdit, ref __IsEnableEdit, value); } }

        private bool __IsEnableIVRAuthPerson = true;

        public bool IsEnableIVRAuthPerson {
            get { return __IsEnableIVRAuthPerson; }
            set { Set(() => IsEnableIVRAuthPerson, ref __IsEnableIVRAuthPerson, value); }
        }

        private string __wIVRLang;
        public string wIVRLang { get { return __wIVRLang; } set { Set(() => wIVRLang, ref __wIVRLang, value); } }

        private string __wExt;

        public string wExt {
            get { return __wExt; }
            set {
                Set(() => wExt, ref __wExt, value);

                if (IVRType == IVRType.CALL_AGENT_IOU) {
                    SysInfo.CiscoIOU = new CiscoModel();
                    SysInfo.CiscoOut = null;
                } else if (SysInfo.CiscoOut == null)
                    SysInfo.CiscoOut = new CiscoModel();


                if (IVRType == IVRType.CALL_AGENT_IOU)

                    SysInfo.CiscoIOU.TelExt = value;
                else
                    SysInfo.CiscoOut.TelExt = value;
            }
        }

        private string __txtInfo = Lang.txtInfoWaitingIVRAuth;

        //public string txtInfo { get { return !string.IsNullOrEmpty(CiscoStatus) ? CiscoStatus : __txtInfo; } set { Set(() => txtInfo, ref __txtInfo, value); } }
        public string txtInfo { get { return __txtInfo; } set { Set(() => txtInfo, ref __txtInfo, value); } }

        private string __ciscoCurrTelExt = "";
        public string CiscoCurrTelExt { get { return __ciscoCurrTelExt; } set { Set(() => CiscoCurrTelExt, ref __ciscoCurrTelExt, value); } }

        private string __ciscoOutStatus = "";
        public string CiscoOutStatus { get { return __ciscoOutStatus; } set { Set(() => CiscoOutStatus, ref __ciscoOutStatus, value); ShowMessage(DialogType.Information, __ciscoOutStatus, 15); RaisePropertyChanged("txtInfo"); } }

        private string __ciscoOutStatusCode = "";

        public string CiscoOutStatusCode {
            get { return __ciscoOutStatusCode; }
            set {
                Set(() => CiscoOutStatusCode, ref __ciscoOutStatusCode, value);
            }
        }

        private string __ciscoIOUStatus = "";
        public string CiscoIOUStatus { get { return __ciscoIOUStatus; } set { Set(() => CiscoIOUStatus, ref __ciscoIOUStatus, value); ShowMessage(DialogType.Information, __ciscoIOUStatus, 15); RaisePropertyChanged("txtInfo"); } }

        private string __ciscoIOUStatusCode = "";

        public string CiscoIOUStatusCode {
            get { return __ciscoIOUStatusCode; }
            set {
                Set(() => CiscoIOUStatusCode, ref __ciscoIOUStatusCode, value);
            }
        }

        private string __ivrPwd = "";

        public string IVRPwd {
            get { return __ivrPwd; }
            set { Set(() => IVRPwd, ref __ivrPwd, value); }
        }

        private string __newPwd = "";

        public string NewPwd {
            get { return __newPwd; }
            set { Set(() => NewPwd, ref __newPwd, value); }
        }

        private string __confPwd = "";

        public string ConfPwd {
            get { return __confPwd; }
            set { Set(() => ConfPwd, ref __confPwd, value); }
        }

        private string __appAuthBtnStr = Lang.btnAppsAuth;

        public string AppAuthBtnStr {
            get {
                return __appAuthBtnStr;
            }
            set {
                Set(() => AppAuthBtnStr, ref __appAuthBtnStr, value);
            }
        }

        private string __ipad3BOAuthBtnStr = Lang.btnIPAD3BOAuth;

        public string Ipad3BOAuthBtnStr {
            get {
                return __ipad3BOAuthBtnStr;
            }
            set {
                Set(() => Ipad3BOAuthBtnStr, ref __ipad3BOAuthBtnStr, value);
            }
        }

        public bool IsEnabledIVRAPPSIP {
            get {
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_IVR_APPSIP", "") == "Y") {
                    return true;
                } else {
                    return false;
                }
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion Binding

        #region Command

        private ICommand __ByPassCommand;

        public ICommand ByPassCommand {
            get {
                if (__ByPassCommand == null) {
                    __ByPassCommand = new RelayCommand(ByPass);
                }
                return __ByPassCommand;
            }
        }

        private ICommand __changeAgentCommand;
        public ICommand ChangeAgentCommand {
            get {
                if (__changeAgentCommand == null) {
                    __changeAgentCommand = new RelayCommand(OnChangeAgentCommand);
                }

                return __changeAgentCommand;
            }
        }

        private ICommand __restartIVRProcessCommand;
        public ICommand RestartIVRProcessCommand {
            get {
                if (__restartIVRProcessCommand == null) {
                    if (__restartIVRProcessCommand == null) {
                        __restartIVRProcessCommand = new RelayCommand(OnRestartIVRProcessCommand);
                    }
                }

                return __restartIVRProcessCommand;
            }
        }

        private ICommand __RemoteInputCommand;

        public ICommand RemoteInputCommand {
            get {
                if (__RemoteInputCommand == null) {
                    __RemoteInputCommand = new RelayCommand<object>((param) => RemoteInput(param as string));
                }
                return __RemoteInputCommand;
            }
        }

        public ICommand CancelCommand { get { return new RelayCommand(() => OnCancelPopUp()); } }

        private ICommand __ChangeMethodCommand;

        public ICommand ChangeMethodCommand {
            get {
                if (__ChangeMethodCommand == null) {
                    __ChangeMethodCommand = new RelayCommand<object>((param) => ChangeMethod(param as string));
                }
                return __ChangeMethodCommand;
            }
        }

        private ICommand __ChangeMethodQueueCommand;

        public ICommand ChangeMethodQueueCommand {
            get {
                if (__ChangeMethodQueueCommand == null) {
                    __ChangeMethodQueueCommand = new RelayCommand<object>((param) => ChangeMethodQueue(param as string));
                }
                return __ChangeMethodQueueCommand;
            }
        }

        private ICommand __switchCiscoLiveCommand;

        public ICommand SwitchCiscoLiveCommand {
            get {
                if (__switchCiscoLiveCommand == null) {
                    __switchCiscoLiveCommand = new RelayCommand<object>((param) => OnSwitchCiscoLive(param as string));
                }
                return __switchCiscoLiveCommand;
            }
        }

        private ICommand __EditCommand;

        public ICommand EditCommand {
            get {
                if (__EditCommand == null) {
                    __EditCommand = new RelayCommand(Edit);
                }
                return __EditCommand;
            }
        }

        private ICommand __SubmitPWDCommand;

        public ICommand SubmitPWDCommand {
            get {
                if (__SubmitPWDCommand == null) {
                    __SubmitPWDCommand = new RelayCommand<object>((param) => SubmitPWD(param));
                }
                return __SubmitPWDCommand;
            }
        }

        private ICommand __SubmitEditCommand;

        public ICommand SubmitEditCommand {
            get {
                if (__SubmitEditCommand == null) {
                    __SubmitEditCommand = new RelayCommand(SubmitEdit);
                }
                return __SubmitEditCommand;
            }
        }

        private ICommand __SubmitEditQueueCommand;

        public ICommand SubmitEditQueueCommand {
            get {
                if (__SubmitEditQueueCommand == null) {
                    __SubmitEditQueueCommand = new RelayCommand(SubmitEditQueue);
                }
                return __SubmitEditQueueCommand;
            }
        }

        private ICommand __editTelExtOutCommand;

        public ICommand EditTelExtOutCommand {
            get {
                if (__editTelExtOutCommand == null) {
                    __editTelExtOutCommand = new RelayCommand(OnEditTelExtOut);
                }

                return __editTelExtOutCommand;
            }
        }

        private ICommand __CheckTelPWDCommand;

        public ICommand CheckTelPWDCommand {
            get {
                if (__CheckTelPWDCommand == null) {
                    __CheckTelPWDCommand = new RelayCommand(CheckTelPWD);
                }
                return __CheckTelPWDCommand;
            }
        }

        private ICommand __CheckTelPWDQueueCommand;

        public ICommand CheckTelPWDQueueCommand {
            get {
                if (__CheckTelPWDQueueCommand == null) {
                    __CheckTelPWDQueueCommand = new RelayCommand(CheckTelPWDQueue);
                }
                return __CheckTelPWDQueueCommand;
            }
        }

        private ICommand __sfPwdResetCommand;

        public ICommand SFPwdResetCommand {
            get {
                if (__sfPwdResetCommand == null) {
                    __sfPwdResetCommand = new RelayCommand(OnSFPwdResetCommand);
                }
                return __sfPwdResetCommand;
            }
        }

        private ICommand __pinVerifyCommand;

        public ICommand PinVerifyCommand {
            get {
                if (__pinVerifyCommand == null) {
                    __pinVerifyCommand = new RelayCommand(OnPinVerifyCommand);
                }
                return __pinVerifyCommand;
            }
        }

        private ICommand __pinResetCommand;

        public ICommand PinResetCommand {
            get {
                if (__pinResetCommand == null) {
                    __pinResetCommand = new RelayCommand(OnPinResetCommand);
                }
                return __pinResetCommand;
            }
        }

        private ICommand __pinUpdateCommand;

        public ICommand PinUpdateCommand {
            get {
                if (__pinUpdateCommand == null) {
                    __pinUpdateCommand = new RelayCommand(OnPinUpdateCommand);
                }
                return __pinUpdateCommand;
            }
        }

        private ICommand __ShowIVRResultCommand;

        public ICommand ShowIVRResultCommand {
            get {
                if (__ShowIVRResultCommand == null) {
                    __ShowIVRResultCommand = new RelayCommand(ShowIVRResult);
                }
                return __ShowIVRResultCommand;
            }
        }

        private ICommand __showCiscoProcessHistoryCommand;

        public ICommand ShowCiscoProcessHistoryCommand {
            get {
                if (__showCiscoProcessHistoryCommand == null) {
                    __showCiscoProcessHistoryCommand = new RelayCommand(ShowCiscoProcessHistory);
                }
                return __showCiscoProcessHistoryCommand;
            }
        }

        private ICommand __showAppIVRProcessHistoryCommand;

        public ICommand ShowAppIVRProcessHistoryCommand {
            get {
                if (__showAppIVRProcessHistoryCommand == null) {
                    __showAppIVRProcessHistoryCommand = new RelayCommand(ShowAppIVRProcessHistory);
                }
                return __showAppIVRProcessHistoryCommand;
            }
        }

        private ICommand __ivrActionVerifyRequestCommand;

        public ICommand IVRActionVerifyRequestCommand {
            get {
                if (__ivrActionVerifyRequestCommand == null) {
                    __ivrActionVerifyRequestCommand = new RelayCommand(OnIVRActionVerifyRequestCommand);
                }
                return __ivrActionVerifyRequestCommand;
            }
        }

        private ICommand __dialCommand;

        public ICommand DialCommand {
            get {
                if (__dialCommand == null) {
                    __dialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __dialCommand;
            }
        }


        private ICommand __redialCommand;

        public ICommand RedialCommand {
            get {
                if (__redialCommand == null) {
                    __redialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __redialCommand;
            }
        }

        private ICommand __appsDialCommand;

        public ICommand APPSDialCommand {
            get {
                if (__appsDialCommand == null) {
                    __appsDialCommand = new RelayCommand<object>((param) => OnDialCommand(param, true));
                }
                return __appsDialCommand;
            }
        }

        private ICommand __appAuthCommand;
        public ICommand AppAuthCommand {
            get {
                if (__appAuthCommand == null) {
                    __appAuthCommand = new RelayCommand(OnAppAuthCommand);
                }
                return __appAuthCommand;
            }
        }


        private ICommand __ipad3BOAuthCommand;
        public ICommand Ipad3BOAuthCommand {
            get {
                if (__ipad3BOAuthCommand == null) {
                    __ipad3BOAuthCommand = new RelayCommand<string>((param) => OnIpad3BOAuthCommand());
                }
                return __ipad3BOAuthCommand;
            }
        }

        private ICommand __appIpad3BOAuthCommand;
        public ICommand AppIpad3BOAuthCommand {
            get {
                if (__appIpad3BOAuthCommand == null) {
                    __appIpad3BOAuthCommand = new RelayCommand<string>((param) => OnAppIpad3BOAuthCommand(""));
                }
                return __appIpad3BOAuthCommand;
            }
        }

        private ICommand __vip3BOAuthCommand;

        public ICommand VIP3BOAuthCommand {
            get {
                if (__vip3BOAuthCommand == null) {
                    __vip3BOAuthCommand = new RelayCommand(OnVIP3BOAuthCommand);
                }
                return __vip3BOAuthCommand;
            }
        }

        private ICommand __appVIP3BOAuthCommand;
        public ICommand AppVIP3BOAuthCommand {
            get {
                if (__appVIP3BOAuthCommand == null) {
                    __appVIP3BOAuthCommand = new RelayCommand<string>((param) => OnAppVIP3BOAuthCommand());
                }
                return __appVIP3BOAuthCommand;
            }
        }

        private ICommand _ShowTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (_ShowTelCommand == null) {
                    _ShowTelCommand = new RelayCommand<object>((param) => OnShowTel());
                }
                return _ShowTelCommand;
            }
        }

        #endregion Command

        #region Function

        private void ByPass() {
            ByPassIVRUpdateUserRid = ((Model.ActionByModel)ParamIn).pByPassUserRid;
            Check_ActionCodeProcess("BYPASS", null);
            ByPassIVRUpdateUserRid = null;
        }

        private void OnChangeAgentCommand() {
            string _curGuid = "";
            string _curTelNo = "";
            string _curCountryCode = "";

            ENUM_CISCO_TYPE _curCiscoType = ENUM_CISCO_TYPE.CALL_IN;

            if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoOut.TelExt) && !string.IsNullOrEmpty(SysInfo.CiscoOut.TelNo)) {
                _curGuid = SysInfo.CiscoOut.Guid;

                //if (SysInfo.CiscoOut.TelNo.Contains("-"))
                _curTelNo = SysInfo.CiscoOut.TelNo;
                _curCountryCode = SysInfo.CiscoOut.CountryCode;
                //else
                //    _curTelNo = SysInfo.CiscoOut.CountryCode + "-" + SysInfo.CiscoOut.TelNo;

                _curCiscoType = ENUM_CISCO_TYPE.CALL_OUT;
            } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIn.TelExt) && !string.IsNullOrEmpty(SysInfo.CiscoIn.TelNo)) {
                _curGuid = SysInfo.CiscoIn.Guid;

                //if (SysInfo.CiscoIn.TelNo.Contains("-"))
                _curTelNo = SysInfo.CiscoIn.TelNo;
                _curCountryCode = SysInfo.CiscoIn.CountryCode;
                //else
                //    _curTelNo = SysInfo.CiscoIn.CountryCode + "-" + SysInfo.CiscoIn.TelNo;

                _curCiscoType = ENUM_CISCO_TYPE.CALL_IN;
            } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIOU.TelExt) && !string.IsNullOrEmpty(SysInfo.CiscoIOU.TelNo)) {
                _curGuid = SysInfo.CiscoIOU.Guid;


                _curTelNo = SysInfo.CiscoIOU.TelNo;
                _curCountryCode = SysInfo.CiscoIOU.CountryCode;


                _curCiscoType = ENUM_CISCO_TYPE.CALL_OUT;
            }

            if (_curGuid == null) {
                MessageBox.Show(Lang.txtNo + Lang.global_txtTelNo + Lang.txtConnected);
                return;
            }

            base.Run_CloseCommand();

            Application.Current.Dispatcher.BeginInvoke(new Action(() => {
                try {
                    Messenger.Default.Send(new CiscoDataMessage {
                        Guid = _curGuid,
                        CountryCode = _curCountryCode,
                        TelNo = _curTelNo,
                        CiscoType = _curCiscoType,
                        IsChangingAgent = true,
                        IsHandled = false
                    });
                } catch { }
            }));
        }

        private void OnRestartIVRProcessCommand() {
            if (MessageBox.Show(Lang.glabal_msgEnsureCiscoCallEnded, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                return;
            }

            string _curGuid = "";
            string _curTelExt = "";
            string _curTelNo = "";

            if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                _curGuid = SysInfo.CiscoOut.Guid;
                _curTelExt = SysInfo.CiscoOut.TelExt;
                _curTelNo = SysInfo.CiscoOut.TelNo;
            } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                _curGuid = SysInfo.CiscoIn.Guid;
                _curTelExt = SysInfo.CiscoIn.TelExt;
                _curTelNo = SysInfo.CiscoIn.TelNo;
            } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                _curGuid = SysInfo.CiscoIOU.Guid;
                _curTelExt = SysInfo.CiscoIOU.TelExt;
                _curTelNo = SysInfo.CiscoIOU.TelNo;
            }

            Messenger.Default.Send(new CiscoStatusMessage {
                Guid = _curGuid,
                TelExt = _curTelExt,
                Status = "1000",
                PIN = "",
                Message = "",
                IsHandled = false
            });
        }

        private string __startRemoteInputIVRPwdStr = Lang.global_txtRemoteMachineInputPassword;

        public string StartRemoteInputIVRPwdStr {
            get { return __startRemoteInputIVRPwdStr; }
            set { Set(() => StartRemoteInputIVRPwdStr, ref __startRemoteInputIVRPwdStr, value); }
        }

        private bool __startRemoteInputIVRPwd = false;

        public bool StartRemoteInputIVRPwd {
            get { return __startRemoteInputIVRPwd; }
            set {
                Set(() => StartRemoteInputIVRPwd, ref __startRemoteInputIVRPwd, value);
                StartRemoteInputIVRPwdStr = (value ? Lang.txtCancel : "") + Lang.global_txtRemoteMachineInputPassword;
            }
        }

        private string __startRemoteInputNewPwdStr = Lang.global_txtRemoteMachineInputPassword;

        public string StartRemoteInputNewPwdStr {
            get { return __startRemoteInputNewPwdStr; }
            set { Set(() => StartRemoteInputNewPwdStr, ref __startRemoteInputNewPwdStr, value); }
        }

        private bool __startRemoteInputNewPwd = false;

        public bool StartRemoteInputNewPwd {
            get { return __startRemoteInputNewPwd; }
            set {
                Set(() => StartRemoteInputNewPwd, ref __startRemoteInputNewPwd, value);
                StartRemoteInputNewPwdStr = (value ? Lang.txtCancel : "") + Lang.global_txtRemoteMachineInputPassword;
            }
        }

        private string __startRemoteInputConfPwdStr = Lang.global_txtRemoteMachineInputPassword;

        public string StartRemoteInputConfPwdStr {
            get { return __startRemoteInputConfPwdStr; }
            set { Set(() => StartRemoteInputConfPwdStr, ref __startRemoteInputConfPwdStr, value); }
        }

        private bool __startRemoteInputConfPwd = false;

        public bool StartRemoteInputConfPwd {
            get { return __startRemoteInputConfPwd; }
            set {
                Set(() => StartRemoteInputConfPwd, ref __startRemoteInputConfPwd, value);
                StartRemoteInputConfPwdStr = (value ? Lang.txtCancel : "") + Lang.global_txtRemoteMachineInputPassword;
            }
        }

        private void RemoteInput(string pInputPWD) {
            if (pInputPWD == "IVRPWD")
                StartRemoteInputIVRPwd = !StartRemoteInputIVRPwd;
            else if (pInputPWD == "NEWPWD")
                StartRemoteInputNewPwd = !StartRemoteInputNewPwd;
            else if (pInputPWD == "CONFPWD")
                StartRemoteInputConfPwd = !StartRemoteInputConfPwd;

            //bool _isCheckAuth = false;
            string _compPort = "COM2";

            using (SerialWrapper _sw = new SerialWrapper(_compPort, 9600, SerialWrapper.StopBits.One, SerialWrapper.Parity.None, 8)) {
                //MessageBox.Show("SerialPort Started");
                try {
                    _sw.Open();
                    Byte[] tx_buffer = new Byte[1];
                    tx_buffer[0] = 0xFF;
                    string rx_buffer = "";
                    bool bContinue = true;

                    DateTime _startTime = DateTime.Now;

                    _sw.Write(tx_buffer);

                    int _currSecDiff = 0;

                    do {
                        Byte[] _buffer = new Byte[64];
                        _sw.Read(_buffer);
                        if (_buffer[0] == 0x3D) {
                            MessageBox.Show(Lang.txtAlready + Lang.txtCancel + Lang.global_txtInput);
                            break;
                        }

                        rx_buffer += System.Text.UTF8Encoding.UTF8.GetString(_buffer, 0, _buffer.Length).Trim('\0');

                        if (rx_buffer.Length > 0) {
                            if (rx_buffer.Substring(rx_buffer.Length - 1, 1) == "=") {
                                bContinue = false;
                                Byte[] _buffer2 = Convert.FromBase64String(rx_buffer);
                                string _pwd = System.Text.UTF8Encoding.UTF8.GetString(_buffer2, 0, _buffer2.Length);
                                //MessageBox.Show(_pwd);
                                if (pInputPWD == "IVRPWD") {
                                    _pwd = _pwd.Trim('\0');
                                    IVRPwd = _pwd;
                                    //if (__IsReqIVRAuth) {
                                    //    SubmitPWD(new string[] { IVRPwd, NewPwd, ConfPwd });
                                    //    _isCheckAuth = true;
                                    //}
                                } else if (pInputPWD == "NEWPWD")
                                    NewPwd = _pwd;
                                else if (pInputPWD == "CONFPWD")
                                    ConfPwd = _pwd;

                                break;
                            }
                        }

                        int _secDiff = (int)(DateTime.Now - _startTime).TotalSeconds;

                        if (DateTime.Now >= _startTime.AddSeconds(60)) {
                            bContinue = false;
                            MessageBox.Show(Lang.txtTimeExceedWaitPeriod + "," + Lang.txtPlease + Lang.txtRetry);
                        }

                        System.Threading.Thread.Sleep(200);

                        if (_secDiff > _currSecDiff) {
                            _sw.Write(tx_buffer);
                            _currSecDiff = _secDiff;
                        }
                    } while (bContinue);
                } catch (Exception ex) {
                    MessageBox.Show(ex.Message + "(" + _compPort + ")");
                } finally {
                    if (pInputPWD == "IVRPWD")
                        StartRemoteInputIVRPwd = !StartRemoteInputIVRPwd;
                    else if (pInputPWD == "NEWPWD")
                        StartRemoteInputNewPwd = !StartRemoteInputNewPwd;
                    else if (pInputPWD == "CONFPWD")
                        StartRemoteInputConfPwd = !StartRemoteInputConfPwd;
                }
            }

            //return _isCheckAuth;
        }

        private void ChangeMethod(string pMethod) {
            IVRMethod = pMethod;
            IsEnableIVRAuthPerson = false;
            if (pMethod == "TEL" && !__InsertedIVR) {
                Set_IVR(null, 'I');
            }
        }

        private void ChangeMethodQueue(string pMethod) {
            IVRMethod = pMethod;
            IsEnableIVRAuthPerson = false;
            if (pMethod == "TEL" && !__InsertedIVR) {
                Set_IVR_Queue(null, 'I');
            }
        }

        private void OnSwitchCiscoLive(string pMethod) {
            IVRMethod = pMethod;
            IsEnableIVRAuthPerson = false;
        }

        private void Edit() {
            IsEdit = true; IsEnableEdit = false;
        }

        private void SubmitEdit() {
            //Reg Ext
            //WPFClientSetting _setting = Utils.GetClientSetting(SysInfo.STR_ENDPOINT);
            //_setting.TelExtNo = int.Parse(wExt);
            //Utils.SetClientSetting(_setting);
            //LoginInfo.wExt = int.Parse(wExt);

            IsEdit = false;
            IsEnableEdit = true;
            Set_IVR(null, 'I');
        }

        private void SubmitEditQueue() {
            //Reg Ext
            //WPFClientSetting _setting = Utils.GetClientSetting(SysInfo.STR_ENDPOINT);
            //_setting.TelExtNo = int.Parse(wExt);
            //Utils.SetClientSetting(_setting);
            //LoginInfo.wExt = int.Parse(wExt);

            IsEdit = false;
            IsEnableEdit = true;
            Set_IVR_Queue(null, 'I');
        }

        private void OnEditTelExtOut() {
            IsEdit = false;
            IsEnableEdit = true;
        }

        private void SubmitPWD(object pPW) {
            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;
            string _ivrPwd = "";
            string _newPwd = "";
            string _confPwd = "";

            switch (IVRType) {
                case IVRType.FIRST_SET_PWD:

                    if (((object[])pPW)[0] is PasswordBox) {
                        _ivrPwd = ((PasswordBox)((object[])pPW)[0]).Password;
                    } else if (pPW is string[]) {
                        _ivrPwd = (pPW as string[])[0];
                    }

                    if (Check_PWDFormat(_ivrPwd)) {
                        __NewIVRPW = _symCrpt.Encrypt(_ivrPwd);
                        Check_ActionCodeProcess("FIRST_SET_PWD", null);
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                    }
                    break;

                case IVRType.RESET_PWD:
                    //修改戶口認証pw時, 戶口密碼Checking
                    string _origDbIvrPwd = string.Empty;
                    string _oldInputPwd = string.Empty;
                    GetAgent_ByKeyRp_Base _u = __repository.GetAgent_ByKey(new GetByAgentCodeIn_Base() { pAgentCodeIn = IVRAuthPerson.wAgentCodeIn });
                    if (_u.msg == "OK") {
                        if (_u.wLst != null && _u.wLst.Count() > 0) {
                            _origDbIvrPwd = _u.wLst.Select(s => s.wIVRPwd).FirstOrDefault();
                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentNotFound);
                            return;
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.global_msgError + ":" + _u.msg);
                        return;
                    }

                    if (((object[])pPW)[1] is PasswordBox) {
                        _oldInputPwd = _newPwd = ((PasswordBox)((object[])pPW)[0]).Password;
                        _newPwd = ((PasswordBox)((object[])pPW)[1]).Password;
                        _confPwd = ((PasswordBox)((object[])pPW)[2]).Password;
                    } else if (pPW is string[]) {
                        _oldInputPwd = (pPW as string[])[0];
                        _newPwd = (pPW as string[])[1];
                        _confPwd = (pPW as string[])[2];
                    }

                    //舊密碼要一致
                    if (_origDbIvrPwd != _symCrpt.Encrypt(_oldInputPwd)) {
                        ShowMessage(DialogType.Caution, Lang.txtPwdMatchError);
                        return;
                    }

                    if (_symCrpt.Encrypt(_newPwd) == _symCrpt.Encrypt(_confPwd)) {
                        if (Check_PWDFormat(_newPwd)) {
                            __NewIVRPW = _symCrpt.Encrypt(((PasswordBox)((object[])pPW)[1]).Password);
                            Check_ActionCodeProcess("RESET_PWD", null);
                        } else {
                            ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgErrPWDNotSame);
                    }
                    break;

                case IVRType.CHECKING_PWD:
                    if (((object[])pPW)[0] is PasswordBox) {
                        _ivrPwd = ((PasswordBox)((object[])pPW)[0]).Password;
                    } else if (pPW is string[]) {
                        _ivrPwd = (pPW as string[])[0];
                    }

                    if ((IVRAuthPerson.wIVRPwd ?? "") == _symCrpt.Encrypt(_ivrPwd)) {
                        ((Model.ActionByModel)ParamIn).pToken = __wToken;
                        ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.PASSED;
                        ((Model.ActionByModel)ParamIn).pAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                        ((Model.ActionByModel)ParamIn).pIVRpw = _symCrpt.Encrypt(_ivrPwd);

                        //Update IVR
                        SysInfo.IVR = new IVRModel();
                        SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                        SysInfo.IVR.wAgentCodeIn = __PageAgentCodeIn;
                        SysInfo.IVR.wCheckAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                        SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_ivrPwd);
                        SysInfo.IVR.wAgentCode_Display = IVRAuthPerson.wAgentCode_Display;

                        GetIVRSuccessResult IVRSuccessData = new GetIVRSuccessResult();
                        IVRSuccessData.wAgentCodeIn = __PageAgentCodeIn;
                        IVRSuccessData.wUpdBy = ((Model.ActionByModel)ParamIn).pUpdBy;
                        IVRSuccessData.wUpdDt = DateTime.UtcNow.AddHours(8);

                        SetIVRSuccessRt _rt = new SetIVRSuccessRt();
                        GetIVRSuccessResult[] _lst = new GetIVRSuccessResult[1];
                        _lst[0] = IVRSuccessData;
                        _rt.pLst = _lst;
                        _rt.bMainCompNo = LoginInfo.wCompMainNo;
                        _rt.bActionType = 'I';
                        SetIVESuccess(_rt);

                        AlertWrongPWDMsg(_ivrPwd);

                        PopupClose(true);
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgErrIVRAuthIncorrect);
                    }
                    break;
            }
        }

        private async void SetIVESuccess(SetIVRSuccessRt pRt) {
            SetIVRSuccessRp _rp = await __repository.SetIVRSuccessAsync(pRt);
        }

        private void CheckTelPWD() {
            try {
                GetPasswordByTokenRp _rp = __IVRrepository.GetPasswordByToken(new GetPasswordByTokenRt() { bToken = __wToken });
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                if (_rp.wRecordCount > 0) {
                    //First Set Password
                    if (IVRType == IVRType.FIRST_SET_PWD) {
                        if (string.IsNullOrEmpty(_rp.wLst.FirstOrDefault().pwd2)) {
                            ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                            return;
                        }

                        if (_rp.wLst.FirstOrDefault().pwd2 == _rp.wLst.FirstOrDefault().pwd3) {
                            if (Check_PWDFormat(_rp.wLst.FirstOrDefault().pwd2)) {
                                __NewIVRPW = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd2);

                                _rp.wLst.FirstOrDefault().rollexEventStatus = _rp.wLst.FirstOrDefault().event_success = "1";
                                Set_IVR(_rp.wLst.FirstOrDefault(), 'U');

                                Check_ActionCodeProcess("FIRST_SET_PWD", null);
                            } else {
                                ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                            }
                        } else {
                            ShowMessage(DialogType.Caution, Lang.msgErrPWDNotSame);
                        }
                        return;
                    }

                    //Try 3 times
                    if (_rp.wLst.FirstOrDefault().pwd == _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "")) {
                        switch (IVRType) {
                            case IVRType.RESET_PWD:

                                if (string.IsNullOrEmpty(_rp.wLst.FirstOrDefault().pwd2)) {
                                    ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                                    return;
                                }

                                if (_rp.wLst.FirstOrDefault().pwd2 == _rp.wLst.FirstOrDefault().pwd3) {
                                    if (Check_PWDFormat(_rp.wLst.FirstOrDefault().pwd2)) {
                                        __NewIVRPW = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd2);

                                        _rp.wLst.FirstOrDefault().rollexEventStatus = _rp.wLst.FirstOrDefault().event_success = "1";
                                        Set_IVR(_rp.wLst.FirstOrDefault(), 'U');

                                        Check_ActionCodeProcess("RESET_PWD", null);
                                    } else {
                                        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                                    }
                                }

                                break;

                            case IVRType.CHECKING_PWD:

                                // Set Success
                                _rp.wLst.FirstOrDefault().rollexEventStatus = _rp.wLst.FirstOrDefault().event_success = "1";

                                if (Set_IVR(_rp.wLst.FirstOrDefault(), 'U')) {
                                    ((Model.ActionByModel)ParamIn).pToken = __wToken;
                                    ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.PASSED;
                                    ((Model.ActionByModel)ParamIn).pAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                                    ((Model.ActionByModel)ParamIn).pIVRpw = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd);

                                    //Update IVR
                                    SysInfo.IVR = new IVRModel();
                                    SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                                    SysInfo.IVR.wAgentCodeIn = __PageAgentCodeIn;
                                    SysInfo.IVR.wCheckAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                                    SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd);
                                    SysInfo.IVR.wAgentCode_Display = IVRAuthPerson.wAgentCode_Display;

                                    GetIVRSuccessResult IVRSuccessData = new GetIVRSuccessResult();
                                    IVRSuccessData.wAgentCodeIn = __PageAgentCodeIn;
                                    IVRSuccessData.wUpdBy = ((Model.ActionByModel)ParamIn).pUpdBy;
                                    IVRSuccessData.wUpdDt = DateTime.UtcNow.AddHours(8);

                                    SetIVRSuccessRt _rt = new SetIVRSuccessRt();
                                    GetIVRSuccessResult[] _lst = new GetIVRSuccessResult[1];
                                    _lst[0] = IVRSuccessData;
                                    _rt.pLst = _lst;
                                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                                    _rt.bActionType = 'I';
                                    SetIVESuccess(_rt);

                                    PopupClose(true);
                                }

                                break;
                        }
                    } else {
                        //Incorrect Password
                        _rp.wLst.FirstOrDefault().rollexFailCount = _rp.wLst.FirstOrDefault().rollexFailCount + 1;
                        if (_rp.wLst.FirstOrDefault().rollexFailCount == 4) {
                            // Set Fail
                            _rp.wLst.FirstOrDefault().rollexEventStatus = _rp.wLst.FirstOrDefault().event_success = "0";

                            if (Set_IVR(_rp.wLst.FirstOrDefault(), 'U')) {
                                ShowMessage(DialogType.Caution, Lang.msgErrIVRAuthFail);
                                PopupClose(false);
                            }
                        } else {
                            if (Set_IVR(_rp.wLst.FirstOrDefault(), 'U')) {
                                ShowMessage(DialogType.Caution, Lang.msgErrIVRAuthIncorrect);
                            }
                        }
                    }
                } else {
                    //missing record.....
                    //發生係相同EXT 同時認證
                    ShowMessage(DialogType.Caution, Lang.msgIVRMissingToken);
                    PopupClose(false);
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, string.Concat(Lang.global_msgError, ex.Message));
                PopupClose(false);
            }
        }

        private void CheckTelPWDQueue() {
            try {
                GetPasswordByToken_QueueRp _rp = __IVRrepository.GetPasswordByToken_Queue(new GetPasswordByToken_QueueRt() { bToken = __wToken });
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt;

                if (_rp.wRecordCount > 0) {
                    //First Set Password
                    if (IVRType == IVRType.FIRST_SET_PWD) {
                        if (string.IsNullOrEmpty(_rp.wLst.FirstOrDefault().pwd2)) {
                            ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                            return;
                        }

                        if (_rp.wLst.FirstOrDefault().pwd2 == _rp.wLst.FirstOrDefault().pwd3) {
                            if (Check_PWDFormat(_rp.wLst.FirstOrDefault().pwd2)) {
                                __NewIVRPW = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd2);

                                _rp.wLst.FirstOrDefault().eventStatus = "1";
                                _rp.wLst.FirstOrDefault().ccxCode = "7";
                                Set_IVR_Queue(_rp.wLst.FirstOrDefault(), 'U');
                                __tmpData = _rp.wLst.FirstOrDefault();

                                Check_ActionCodeProcess("FIRST_SET_PWD", null);
                            } else {
                                ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                            }
                        } else {
                            ShowMessage(DialogType.Caution, Lang.msgErrPWDNotSame);
                        }
                        return;
                    }

                    //Try 3 times
                    if (_rp.wLst.FirstOrDefault().pwd == _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "")) {
                        switch (IVRType) {
                            case IVRType.RESET_PWD:

                                if (string.IsNullOrEmpty(_rp.wLst.FirstOrDefault().pwd2)) {
                                    ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                                    return;
                                }

                                if (_rp.wLst.FirstOrDefault().pwd2 == _rp.wLst.FirstOrDefault().pwd3) {
                                    if (Check_PWDFormat(_rp.wLst.FirstOrDefault().pwd2)) {
                                        __NewIVRPW = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd2);

                                        _rp.wLst.FirstOrDefault().eventStatus = "1";
                                        _rp.wLst.FirstOrDefault().ccxCode = "7";
                                        _rp.wLst.FirstOrDefault().pwdRollex = _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "");
                                        Set_IVR_Queue(_rp.wLst.FirstOrDefault(), 'U');
                                        __tmpData = _rp.wLst.FirstOrDefault();
                                        Check_ActionCodeProcess("RESET_PWD", null);
                                    } else {
                                        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
                                    }
                                }

                                break;

                            case IVRType.CHECKING_PWD:

                                // Set Success
                                _rp.wLst.FirstOrDefault().eventStatus = "1";
                                _rp.wLst.FirstOrDefault().ccxCode = "7";
                                _rp.wLst.FirstOrDefault().pwdRollex = _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "");
                                if (Set_IVR_Queue(_rp.wLst.FirstOrDefault(), 'U')) {
                                    ((Model.ActionByModel)ParamIn).pToken = __wToken;
                                    ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.PASSED;
                                    ((Model.ActionByModel)ParamIn).pAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                                    ((Model.ActionByModel)ParamIn).pIVRpw = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd);

                                    //Update IVR
                                    SysInfo.IVR = new IVRModel();
                                    SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                                    SysInfo.IVR.wAgentCodeIn = __PageAgentCodeIn;
                                    SysInfo.IVR.wCheckAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                                    SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_rp.wLst.FirstOrDefault().pwd);
                                    SysInfo.IVR.wAgentCode_Display = IVRAuthPerson.wAgentCode_Display;

                                    GetIVRSuccessResult IVRSuccessData = new GetIVRSuccessResult();
                                    IVRSuccessData.wAgentCodeIn = __PageAgentCodeIn;
                                    IVRSuccessData.wUpdBy = ((Model.ActionByModel)ParamIn).pUpdBy;
                                    IVRSuccessData.wUpdDt = DateTime.UtcNow.AddHours(8);

                                    SetIVRSuccessRt _rt = new SetIVRSuccessRt();
                                    GetIVRSuccessResult[] _lst = new GetIVRSuccessResult[1];
                                    _lst[0] = IVRSuccessData;
                                    _rt.pLst = _lst;
                                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                                    _rt.bActionType = 'I';
                                    SetIVESuccess(_rt);

                                    PopupClose(true);
                                }

                                break;
                        }
                    } else {
                        //Incorrect Password
                        _rp.wLst.FirstOrDefault().trialCount = _rp.wLst.FirstOrDefault().trialCount;
                        if (_rp.wLst.FirstOrDefault().trialCount == 4) {
                            // Set Fail
                            _rp.wLst.FirstOrDefault().eventStatus = "-1";
                            _rp.wLst.FirstOrDefault().ccxCode = "6";
                            _rp.wLst.FirstOrDefault().pwdRollex = _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "");
                            if (Set_IVR_Queue(_rp.wLst.FirstOrDefault(), 'U')) {
                                //GetPasswordByToken_QueueResult newQueue = new GetPasswordByToken_QueueResult();
                                //newQueue = _rp.wLst.FirstOrDefault();
                                //Set_IVR_Queue(newQueue, 'I', newQueue.trialCount + 1);
                                ShowMessage(DialogType.Caution, Lang.msgErrIVRAuthFail);
                                PopupClose(false);
                            }
                        } else {
                            _rp.wLst.FirstOrDefault().eventStatus = "-1";
                            _rp.wLst.FirstOrDefault().ccxCode = "6";
                            _rp.wLst.FirstOrDefault().pwdRollex = _symCrpt.Aes_Decrypt(IVRAuthPerson.wIVRPwd ?? "");
                            if (Set_IVR_Queue(_rp.wLst.FirstOrDefault(), 'U')) {
                                //GetPasswordByToken_QueueResult newQueue = new GetPasswordByToken_QueueResult();
                                //newQueue = _rp.wLst.FirstOrDefault();
                                //Set_IVR_Queue(newQueue, 'I', newQueue.trialCount + 1);
                                ShowMessage(DialogType.Caution, Lang.msgErrIVRAuthIncorrect);
                            }
                        }
                    }
                } else {
                    //missing record.....
                    //發生係相同EXT 同時認證
                    ShowMessage(DialogType.Caution, Lang.msgIVRMissingToken);
                    PopupClose(false);
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, string.Concat(Lang.global_msgError, ex.Message));
                PopupClose(false);
            }
        }

        private void ShowCiscoProcessHistory() {
            string _historyStr = "";

            if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.StatusHistory)) {
                _historyStr += (string.IsNullOrEmpty(SysInfo.CiscoOut.AgentName) ? "" : (SysInfo.CiscoOut.AgentCode + "(" + SysInfo.CiscoOut.AgentName + "), "))
                           + Lang.txtCiscoExt + ": " + SysInfo.CiscoOut.TelExt + "(" + SysInfo.CiscoOut.Guid + ")\r\n";

                _historyStr += "------------------------------\r\n";

                _historyStr += SysInfo.CiscoOut.StatusHistory;
            } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.StatusHistory)) {
                _historyStr += (string.IsNullOrEmpty(SysInfo.CiscoIn.AgentName) ? "" : (SysInfo.CiscoIn.AgentCode + "(" + SysInfo.CiscoIn.AgentName + "), "))
                           + Lang.txtCiscoExt + ": " + SysInfo.CiscoIn.TelExt + "(" + SysInfo.CiscoIn.Guid + ")\r\n";

                _historyStr += "------------------------------\r\n";

                _historyStr += SysInfo.CiscoIn.StatusHistory;

            } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.StatusHistory)) {
                _historyStr += (string.IsNullOrEmpty(SysInfo.CiscoIOU.AgentName) ? "" : (SysInfo.CiscoIOU.AgentCode + "(" + SysInfo.CiscoIOU.AgentName + "), "))
                           + Lang.txtCiscoExt + ": " + SysInfo.CiscoIOU.TelExt + "(" + SysInfo.CiscoIOU.Guid + ")\r\n";

                _historyStr += "------------------------------\r\n";

                _historyStr += SysInfo.CiscoIOU.StatusHistory;
            } else {
                _historyStr = Lang.global_msgNoRecord;
            }

            ShowMessage(DialogType.Information, _historyStr, 60 * 3);
        }

        private void ShowAppIVRProcessHistory() {
            string _historyStr = "";

            if (SysInfo.CiscoAppIVR != null && !string.IsNullOrEmpty(SysInfo.CiscoAppIVR.StatusHistory)) {
                _historyStr += (string.IsNullOrEmpty(SysInfo.CiscoAppIVR.AgentName) ? "" : (SysInfo.CiscoAppIVR.AgentCode + "(" + SysInfo.CiscoAppIVR.AgentName + "), "))
                           + Lang.txtCiscoExt + ": " + SysInfo.CiscoAppIVR.TelExt + "(" + SysInfo.CiscoAppIVR.Guid + ")\r\n";

                _historyStr += "------------------------------\r\n";

                _historyStr += SysInfo.CiscoAppIVR.StatusHistory;
            } else {
                _historyStr = Lang.global_msgNoRecord;
            }

            ShowMessage(DialogType.Information, _historyStr, 60 * 3);
        }

        private void OnIVRActionVerifyRequestCommand() {
            //demo 不要Push下面一行
            //__guid = "TestingActionVerificationProcess";

            if (!string.IsNullOrEmpty(__guid)) {
                base.PopupClose();
                Application.Current.Dispatcher.BeginInvoke(new Action(() => {
                    try {
                        CreatePopup(typeof(PopupIVRActionVerifyRequestView), "", new Model.ActionByModel() { pAgentCodeIn = ((Model.ActionByModel)ParamIn).pAgentCodeIn, bData = wIVRLang, bGuid = __guid }, true);
                    } catch { }
                }));
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgErrGuidIsNull);
            }

        }



        private async void ShowIVRResult() {
            try {
                GetQueueMessageByTokenRp _rp = await __IVRrepository.GetQueueMessageByTokenAsync(new GetQueueMessageByTokenRt() { bToken = __wToken });
                string msg = "";
                if (_rp.wRecordCount > 0) {
                    foreach (GetQueueMessageByTokenResult record in _rp.wLst) {
                        msg += (string.IsNullOrEmpty(msg) ? "" : "\r\n") + record.trialCount + " : " + record.ccxMessage;
                    }
                }
                ShowMessage(DialogType.Information, msg);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Concat(Lang.global_msgError, ex.Message));
            }
        }

        private bool CheckSFPwdReset(string AgentCodeIn, string Tel) {
            if (!string.IsNullOrEmpty(Tel) && !string.IsNullOrEmpty(AgentCodeIn)) {
                GetUsrSMSTel_ByTelRp _telrp = null;
                string _checkTel = IVRAuthPerson.wTel.Substring(IVRAuthPerson.wTel.IndexOf('-'), IVRAuthPerson.wTel.Length - IVRAuthPerson.wTel.IndexOf('-')).Replace("-", "");
                _telrp = __IVRrepository.GetUsrSMSTel_ByTel(new GetUsrSMSTel_ByTelRt() { pAgentCodeIn = AgentCodeIn, pTel = _checkTel });
                if (_telrp.wStatus) {
                    return true;
                }
            }
            return false;
        }

        private async void OnDialCommand(object pRecord, bool pIsAPPS = false) {
            if (string.IsNullOrEmpty(wExt) || wExt == "0") {
                Edit();
                ShowMessage(DialogType.Caution, Lang.msgInfoIVRMissingTelExt);
                return;
            }

            if (!SysInfo.SignalRConnected && AllowCiscoIVR == "Y") {
                ShowMessage(DialogType.Warning, Lang.glabal_msgRetryForSignalRDisconnected);
                return;
            }

            //if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
            //    ShowMessage(DialogType.Warning, Lang.txtCannot + Lang.txtDial + " \r\n--> " + CiscoOutStatus);
            //    return;
            //}

            if (pRecord is GetIVRAuthPersonResult) {
                GetIVRAuthPersonResult _authPerson = pRecord as GetIVRAuthPersonResult;

                try {


                    string _tel = _authPerson.wTel;

                    if (string.IsNullOrEmpty(_tel)) {
                        ShowMessage(DialogType.Warning, Lang.global_txtAgent + Lang.txtNo + Lang.global_txtTelNo);
                        return;
                    }

                    if (_tel.Contains("-"))
                        _tel = _tel.Substring(_authPerson.wTel.IndexOf('-'), _authPerson.wTel.Length - _authPerson.wTel.IndexOf('-')).Replace("-", "");

                    string _countryCode = _authPerson.wDialCode;
                    if (string.IsNullOrEmpty(_countryCode)) {
                        if (_authPerson.wTel.Contains("-")) {
                            _countryCode = _authPerson.wTel.Substring(0, _authPerson.wTel.IndexOf('-'));

                            if (_countryCode != null)
                                _countryCode = _countryCode.Replace("+", "");
                        }
                    }

                    if (IVRType == IVRType.CALL_AGENT_IOU) {
                        #region ciscoIOU
                        string _oldGuid = SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid : "";

                        SetCiscoAPIRp _rp = null;

                        StartedDial = true;
                        if (IVRAuthPerson != null) {
                            IVRAuthPerson.wIsDialing = true;
                        }

                        if (IsEnabledIVRAPPSIP && pIsAPPS) {
                            //OP#21393 APPS撥號
                            if (string.IsNullOrEmpty(_oldGuid))
                                _rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pAppCode = IVRAuthPerson.wAppCode, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                            //_rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel });
                            else
                                _rp = __IVRrepository.SetAPIRedial(new SetAPIRedialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pOldGuid = _oldGuid, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pAppCode = IVRAuthPerson.wAppCode, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                        } else {
                            if (string.IsNullOrEmpty(_oldGuid))
                                _rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                            //_rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel });
                            else
                                _rp = __IVRrepository.SetAPIRedial(new SetAPIRedialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pOldGuid = _oldGuid, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                        }

                        if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
                            if (string.IsNullOrEmpty(_oldGuid)) {
                                if (SysInfo.CiscoIOU == null)
                                    SysInfo.CiscoIOU = new CiscoModel();
                            } else {
                                //reset previous outcoming info as redial success
                                SysInfo.CiscoIOU = null;
                                SysInfo.CiscoIOU = new CiscoModel();
                                IVRAuthPersonData.Where(w => w.wCiscoStatus.wGuid == _oldGuid).ToList().ForEach(fe => fe.wCiscoStatus = null);
                            }

                            if (IVRAuthPerson != null) {
                                //If click to dial success, should be ringing
                                IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = _rp.guid, wInOutType = CiscoInOutType.Out, wStatusCode = "1180", wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };
                                CiscoIOUStatus = Lang.txtProcess + Lang.txtDial + "(1180)";

                                SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoIOUStatus + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
                                RaisePropertyChanged("IsCiscoStarted");
                            }

                            SysInfo.CiscoIOU.Guid = _rp.guid;
                            SysInfo.CiscoIOU.TelExt = wExt;
                            SysInfo.CiscoIOU.AgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                            SysInfo.CiscoIOU.AgentName = IVRAuthPerson.wCName;
                            SysInfo.CiscoIOU.CountryCode = IVRAuthPerson.wDialCode;

                            string _authTel = IVRAuthPerson.wTel;
                            if (_authTel.Contains("-"))
                                _authTel = _authTel.Substring(_authTel.IndexOf('-'), _authTel.Length - _authTel.IndexOf('-')).Replace("-", "");

                            SysInfo.CiscoIOU.TelNo = _authTel;
                            SysInfo.CiscoIOU.Status = "1180";

                            //OP#21393 APPS撥號
                            if (IsEnabledIVRAPPSIP && pIsAPPS) {
                                SysInfo.CiscoIOU.IsAppSIP = true;
                            }

                            RaisePropertyChanged("CurrentProcessingCiscoInfo");
                            RaisePropertyChanged("AllowIVRAction");
                            RaisePropertyChanged("AllowSFPwdResetAction");
                            RaisePropertyChanged("AllowRestartIVRAction");

                            if (IVRAuthPerson != null) {
                                IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIOU.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoIOU.Status, wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };
                            }




                            //ShowMessage(DialogType.Information, Lang.txtDialing + "(" + _authPerson.wTel + ")", 15);
                            //ShowMessage(DialogType.Information, Lang.txtDialing);
                            //if (IVRType == IVRType.CALL_AGENT)
                            //    base.PopupClose();
                        } else {
                            (from p in IOUDtlList
                             where p.wAgentCodeIn == IVRAuthPerson.wAgentCodeIn
                             select p).ToList()
                                       .ForEach(
                                               x => {
                                                   x.wKey = SysInfo.CiscoIOU.Guid;
                                                   x.wStatus = "1000";//SysInfo.CiscoIOU.Status;
                                                   x.RecordState = "U";
                                               });


                            await UpdateIOUDialDtl();

                            this.ParamOut = new ModelBase() {
                                bFunctionCd = this.FunctionCd,
                                bData = this.IOUDtlList.ToList()
                            };



                            string _errMsg = "";

                            if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                                _errMsg = "\r\n" + _rp.msg;

                            if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                                _errMsg += "\r\n" + _rp.data.error;





                            MessageBox.Show(Lang.txtDial + Lang.msgErrFail + "(" + _authPerson.wTel + ")" + _errMsg);
                        }

                        #endregion
                    } else {
                        #region ciscoOut
                        string _oldGuid = SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid : "";

                        SetCiscoAPIRp _rp = null;

                        StartedDial = true;
                        if (IVRAuthPerson != null) {
                            IVRAuthPerson.wIsDialing = true;
                        }

                        if (IsEnabledIVRAPPSIP && pIsAPPS) {
                            if (string.IsNullOrEmpty(_oldGuid))
                                _rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pAppCode = IVRAuthPerson.wAppCode, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                            else
                                _rp = __IVRrepository.SetAPIRedial(new SetAPIRedialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pOldGuid = _oldGuid, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pAppCode = IVRAuthPerson.wAppCode, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                        } else {
                            if (string.IsNullOrEmpty(_oldGuid))
                                _rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                            else
                                _rp = __IVRrepository.SetAPIRedial(new SetAPIRedialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pAgentCodeIn_Old = IVRAuthPerson.wAgentCode_Old, pOldGuid = _oldGuid, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel, pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0) });
                        }

                        if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
                            if (string.IsNullOrEmpty(_oldGuid)) {
                                if (SysInfo.CiscoOut == null)
                                    SysInfo.CiscoOut = new CiscoModel();
                            } else {
                                //reset previous outcoming info as redial success
                                SysInfo.CiscoOut = null;
                                SysInfo.CiscoOut = new CiscoModel();
                                IVRAuthPersonData.Where(w => w.wCiscoStatus.wGuid == _oldGuid).ToList().ForEach(fe => fe.wCiscoStatus = null);
                            }

                            if (IVRAuthPerson != null) {
                                //If click to dial success, should be ringing
                                IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = _rp.guid, wInOutType = CiscoInOutType.Out, wStatusCode = "1180", wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
                                CiscoOutStatus = Lang.txtProcess + Lang.txtDial + "(1180)";

                                SysInfo.CiscoOut.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoOutStatus + "\r\n" + SysInfo.CiscoOut.StatusHistory;
                                RaisePropertyChanged("IsCiscoStarted");
                            }

                            SysInfo.CiscoOut.Guid = _rp.guid;
                            SysInfo.CiscoOut.TelExt = wExt;
                            SysInfo.CiscoOut.AgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                            SysInfo.CiscoOut.AgentName = IVRAuthPerson.wCName;
                            SysInfo.CiscoOut.CountryCode = IVRAuthPerson.wDialCode;

                            string _authTel = IVRAuthPerson.wTel;
                            if (_authTel.Contains("-"))
                                _authTel = _authTel.Substring(_authTel.IndexOf('-'), _authTel.Length - _authTel.IndexOf('-')).Replace("-", "");

                            SysInfo.CiscoOut.TelNo = _authTel;
                            SysInfo.CiscoOut.Status = "1180";

                            //OP#21393 APPS撥號
                            if (IsEnabledIVRAPPSIP && pIsAPPS) {
                                SysInfo.CiscoOut.IsAppSIP = true;
                            }

                            RaisePropertyChanged("CurrentProcessingCiscoInfo");
                            RaisePropertyChanged("AllowIVRAction");
                            RaisePropertyChanged("AllowSFPwdResetAction");
                            RaisePropertyChanged("AllowRestartIVRAction");

                            if (IVRAuthPerson != null) {
                                IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoOut.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoOut.Status, wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
                            }


                            //ShowMessage(DialogType.Information, Lang.txtDialing + "(" + _authPerson.wTel + ")", 15);
                            //ShowMessage(DialogType.Information, Lang.txtDialing);
                            //if (IVRType == IVRType.CALL_AGENT)
                            //    base.PopupClose();
                        } else {
                            string _errMsg = "";

                            if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                                _errMsg = "\r\n" + _rp.msg;

                            if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                                _errMsg += "\r\n" + _rp.data.error;

                            MessageBox.Show(Lang.txtDial + Lang.msgErrFail + "(" + _authPerson.wTel + ")" + _errMsg);
                        }

                        #endregion
                    }
                    if (!string.IsNullOrEmpty(IVRAuthPerson.wTel) && !string.IsNullOrEmpty(IVRAuthPerson.wAgentCodeIn)) {
                        AllowSFPwdReset = CheckSFPwdReset(IVRAuthPerson.wAgentCodeIn, IVRAuthPerson.wTel);
                    }
                } catch (Exception ex) {
                    MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
                } finally {
                    StartedDial = false;

                    if (IVRAuthPerson != null) {
                        IVRAuthPerson.wIsDialing = false;
                    }
                }

            }


        }



        private void OnAppAuthCommand() {
            //if (IVRAuthPerson == null) {
            //    MessageBox.Show(Lang.txtNo + Lang.txtSelect + Lang.global_txtAgent);
            //    return;
            //}

            //try {
            //    string _tel = IVRAuthPerson.wTel;
            //    string _action = "";
            //    bool _IsPassReset = false;

            //    if (string.IsNullOrEmpty(_tel)) {
            //        ShowMessage(DialogType.Warning, Lang.global_txtAgent + Lang.txtNo + Lang.global_txtTelNo);
            //        return;
            //    }

            //    string[] _telArr = _tel.Replace("+", "").Split('-');

            //    string _telNo = "";
            //    string _countryCode = "";
            //    if (_telArr.Length == 2) {
            //        _countryCode = _telArr[0];
            //        _telNo = _telArr[1];
            //    } else {
            //        ShowMessage(DialogType.Warning, Lang.txtPhone + Lang.txtNo + Lang.txtCountryCode);
            //        return;
            //    }

            //    //if (_tel.Contains("-"))
            //    //    _tel = _tel.Substring(IVRAuthPerson.wTel.IndexOf('-'), IVRAuthPerson.wTel.Length - IVRAuthPerson.wTel.IndexOf('-')).Replace("-", "");


            //    // Set action
            //    switch (IVRType) {
            //        case IVRType.CHECKING_PWD:
            //            _action = "P";

            //            if (NeedCheck_IVRPWD_And_NotMatch() == true) {
            //                _action = "C";
            //                _IsPassReset = true;
            //            }

            //            break;
            //        case IVRType.FIRST_SET_PWD:
            //            _action = "R";
            //            break;
            //        case IVRType.RESET_PWD:
            //            _action = "C";
            //            break;
            //    }

            //    GetAppsLatestStatusRt _rt = new GetAppsLatestStatusRt();
            //    _rt.pAgentCodeIn = __PageAgentType == "AGENT" || string.IsNullOrEmpty(__PageAgentType) ? __PageAgentCodeIn : IVRAuthPerson.wUpLvlAgentCodeIn;
            //    _rt.pAgentCodeIn_Auth = _rt.pAgentCodeIn == IVRAuthPerson.wAgentCodeIn ? "" : IVRAuthPerson.wAgentCodeIn;
            //    _rt.pRequestAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
            //    _rt.pGuid = IVRMethod == "TEL" ?
            //            SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid :
            //            SysInfo.CiscoIn != null ? SysInfo.CiscoIn.Guid :
            //            SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid :
            //            "" : //  CiscoOut, CiscoIn 都無 GUID
            //            ""; // New GUID

            //    _rt.pExtIn = LoginInfo.TelExt;
            //    _rt.pExtOut = wExt;
            //    _rt.pTelNo = _telNo;
            //    _rt.pCountryCode = _countryCode;
            //    _rt.pAction = _action;

            //    if (SysInfo.mSysTable.Where(q => q.wItemCode == "APPS_IVR_FULLPW_On_Off").Select(s => s.wValue).FirstOrDefault() == "Y") {
            //        _rt.pVerifyDigits = "";
            //    } else {
            //        _rt.pVerifyDigits = Func.GetVerifyDigits(IVRAuthPerson.wIVRPwd, 4, IVRType);
            //    }


            //    GetAppsLatestStatusRp _rp = new GetAppsLatestStatusRp();
            //    SC_SetRequestIDResult _requestLst = new SC_SetRequestIDResult();

            //    _rp = __IVRrepository.GetAppsLatestStatus(_rt);

            //    if (_rp != null) {
            //        if (_rp.msg == "OK") {
            //            _requestLst = _rp._RequestIDLst.FirstOrDefault();

            //            if (_rp.wStatus == "A") {
            //                this.SendSMS(_requestLst.wOneTimePassword, _requestLst.wRequestID);

            //                if (_rt.pGuid == "") {
            //                    SysInfo.CiscoAppIVR = null;
            //                    SysInfo.CiscoAppIVR = new CiscoModel() { Guid = _rp.Guid, AgentCodeIn = _rt.pRequestAgentCodeIn, AgentCode = IVRAuthPerson.wAgentCode_Display, AgentIVR = IVRAuthPerson.wIVRPwd, TargetAgentCodeIn = __PageAgentCodeIn, TelExt = LoginInfo.TelExt, Status = "1200", RequestID = _requestLst.wRequestID, IsPassReset = _IsPassReset };
            //                }

            //                Messenger.Default.Send(new CiscoStatusMessage {
            //                    IsStatusMonitor = true,
            //                    IsHandled = true
            //                });

            //                RaisePropertyChanged("AllowAppIVRAction");
            //            }
            //        } else {
            //            ShowMessage(DialogType.Error, _rp.msg);
            //        }
            //    }

            //} catch (Exception ex) {
            //    MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
            //}
        }

        private void OnIpad3BOAuthCommand(string pDevice = "") {
            if (IVRAuthPerson == null) {
                MessageBox.Show(Lang.txtNo + Lang.txtSelect + Lang.global_txtAgent);
                return;
            }

            try {
                string _action = "";
                bool _IsPassReset = false;

                // Set action
                switch (IVRType) {
                    case IVRType.CHECKING_PWD:
                        _action = "P";

                        if (NeedCheck_IVRPWD_And_NotMatch() == true) {
                            _action = "C";
                            _IsPassReset = true;
                        }

                        break;
                    case IVRType.FIRST_SET_PWD:
                        _action = "R";
                        break;
                    case IVRType.RESET_PWD:
                        _action = "C";
                        break;
                }


                GetAgent_ByKeyRp_Base _u = __repository.GetAgent_ByKey(new GetByAgentCodeIn_Base() { pAgentCodeIn = IVRAuthPerson.wAgentCodeIn });

                string _wCName = "";
                string _wAccountType = "";
                string _wLang = "";

                if (_u.wRecordCount > 0) {
                    _wCName = _u.wLst.FirstOrDefault().wCName;
                    _wAccountType = _u.wLst.FirstOrDefault().wAccountType;
                    _wLang = _u.wLst.FirstOrDefault().wLang1;

                }


                PostAgentPasswordActionRt _rt = new PostAgentPasswordActionRt();
                _rt.pSC_ON_OFF = false;
                _rt.pAgentCodeIn = __PageAgentType == "AGENT" || string.IsNullOrEmpty(__PageAgentType) ? __PageAgentCodeIn : IVRAuthPerson.wUpLvlAgentCodeIn;
                _rt.pAgentCodeIn_Auth = _rt.pAgentCodeIn == IVRAuthPerson.wAgentCodeIn ? "" : IVRAuthPerson.wAgentCodeIn;
                _rt.pRequestAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                _rt.pAgentCode = IVRAuthPerson.wAgentCode;
                _rt.pCName = _wCName;
                _rt.pGuid = IVRMethod == "TEL" ?
                        SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid :
                        SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid :
                        SysInfo.CiscoIn != null ? SysInfo.CiscoIn.Guid :
                        "" : //  CiscoOut, CiscoIn 都無 GUID
                        ""; // New GUID

                _rt.pExtIn = LoginInfo.TelExt;
                _rt.pExtOut = wExt;
                _rt.pTelNo = "";
                _rt.pCountryCode = "";
                _rt.pAction = _action;
                _rt.pAccountType = _wAccountType;
                _rt.pLanguage = _wLang;
                _rt.pVerifyDigits = "";//Func.GetVerifyDigits(IVRAuthPerson.wIVRPwd, 4, IVRType);
                _rt.pDevice = string.IsNullOrEmpty(pDevice) ? LoginInfo.wDevice : pDevice;
                _rt.pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0);

                PostAgentPasswordActionRp _rp = new PostAgentPasswordActionRp();
                SC_SetRequestIDResult _requestLst = new SC_SetRequestIDResult();

                if (((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == 0 && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y") ||
                    ((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == LoginInfo.wCompNo && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y")) {
                    _rt.pSC_ON_OFF = true;
                }

                _rp = __IVRrepository.PostAgentPasswordAction(_rt);


                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        _requestLst = _rp._RequestIDLst.FirstOrDefault();


                        if (_rt.pGuid == "") {
                            SysInfo.CiscoAppIVR = null;
                            SysInfo.CiscoAppIVR = new CiscoModel() { Guid = _rp.Guid, AgentCodeIn = _rt.pRequestAgentCodeIn, AgentCode = IVRAuthPerson.wAgentCode_Display, AgentIVR = IVRAuthPerson.wIVRPwd, TargetAgentCodeIn = __PageAgentCodeIn, TelExt = LoginInfo.TelExt, Status = "1200", RequestID = _requestLst.wRequestID, IsPassReset = _IsPassReset };
                        }

                        Messenger.Default.Send(new CiscoStatusMessage {
                            IsStatusMonitor = true,
                            IsHandled = true
                        });

                        RaisePropertyChanged("AllowAppIVRAction");

                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                }

            } catch (Exception ex) {
                MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
            }
        }

        private void OnAppIpad3BOAuthCommand(string pDevice = "") {

            if (IVRAuthPerson == null) {
                MessageBox.Show(Lang.txtNo + Lang.txtSelect + Lang.global_txtAgent);
                return;
            }

            string generatedGUID = "";
            string _action = "";
            bool _IsPassReset = false;


            // Set action
            switch (IVRType) {
                case IVRType.CHECKING_PWD:
                    _action = "P";

                    if (NeedCheck_IVRPWD_And_NotMatch() == true) {
                        _action = "C";
                        _IsPassReset = true;
                    }


                    break;
                case IVRType.FIRST_SET_PWD:
                    _action = "R";
                    break;
                case IVRType.RESET_PWD:
                    _action = "C";
                    break;
            }

            #region App Auth

            //try {
            //    string _tel = IVRAuthPerson.wTel;

            //    if (string.IsNullOrEmpty(_tel)) {
            //        ShowMessage(DialogType.Warning, Lang.global_txtAgent + Lang.txtNo + Lang.global_txtTelNo);
            //        return;
            //    }

            //    string[] _telArr = _tel.Replace("+", "").Split('-');

            //    string _telNo = "";
            //    string _countryCode = "";
            //    if (_telArr.Length == 2) {
            //        _countryCode = _telArr[0];
            //        _telNo = _telArr[1];
            //    } else {
            //        ShowMessage(DialogType.Warning, Lang.txtPhone + Lang.txtNo + Lang.txtCountryCode);
            //        return;
            //    }

            //    GetAppsLatestStatusRt _rt = new GetAppsLatestStatusRt();
            //    _rt.pAgentCodeIn = __PageAgentType == "AGENT" || string.IsNullOrEmpty(__PageAgentType) ? __PageAgentCodeIn : IVRAuthPerson.wUpLvlAgentCodeIn;
            //    _rt.pAgentCodeIn_Auth = _rt.pAgentCodeIn == IVRAuthPerson.wAgentCodeIn ? "" : IVRAuthPerson.wAgentCodeIn;
            //    _rt.pRequestAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
            //    _rt.pGuid = IVRMethod == "TEL" ?
            //            SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid :
            //            SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid :
            //            SysInfo.CiscoIn != null ? SysInfo.CiscoIn.Guid :
            //            "" : //  CiscoOut, CiscoIn 都無 GUID
            //            ""; // New GUID

            //    _rt.pExtIn = LoginInfo.TelExt;
            //    _rt.pExtOut = wExt;
            //    _rt.pTelNo = _telNo;
            //    _rt.pCountryCode = _countryCode;
            //    _rt.pAction = _action;

            //    if (SysInfo.mSysTable.Where(q => q.wItemCode == "APPS_IVR_FULLPW_On_Off").Select(s => s.wValue).FirstOrDefault() == "Y") {
            //        _rt.pVerifyDigits = "";
            //    } else {
            //        _rt.pVerifyDigits = Func.GetVerifyDigits(IVRAuthPerson.wIVRPwd, 4, IVRType);
            //    }

            //    GetAppsLatestStatusRp _rp = new GetAppsLatestStatusRp();
            //    SC_SetRequestIDResult _requestLst = new SC_SetRequestIDResult();

            //    _rp = __IVRrepository.GetAppsLatestStatus(_rt);

            //    if (_rp != null) {
            //        if (_rp.msg == "OK") {
            //            _requestLst = _rp._RequestIDLst.FirstOrDefault();
            //            generatedGUID = _rp.Guid;
            //            if (_rp.wStatus == "A") {
            //                this.SendSMS(_requestLst.wOneTimePassword, _requestLst.wRequestID);

            //                if (_rt.pGuid == "") {
            //                    SysInfo.CiscoAppIVR = null;
            //                    SysInfo.CiscoAppIVR = new CiscoModel() { Guid = _rp.Guid, AgentCodeIn = _rt.pRequestAgentCodeIn, AgentCode = IVRAuthPerson.wAgentCode_Display, AgentIVR = IVRAuthPerson.wIVRPwd, TargetAgentCodeIn = __PageAgentCodeIn, TelExt = LoginInfo.TelExt, Status = "1200", RequestID = _requestLst.wRequestID, IsPassReset = _IsPassReset };
            //                }

            //                Messenger.Default.Send(new CiscoStatusMessage {
            //                    IsStatusMonitor = true,
            //                    IsHandled = true
            //                });

            //                RaisePropertyChanged("AllowAppIVRAction");
            //            }
            //        } else {

            //            switch (_rp.msg) {
            //                case "INACTIVE":
            //                    ShowMessage(DialogType.Error, Lang.global_msgSUNAPPS_INACTIVE);
            //                    break;
            //                default:
            //                    ShowMessage(DialogType.Error, _rp.msg);
            //                    break;
            //            }

            //        }
            //    }

            //} catch (Exception ex) {
            //    MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
            //    return;
            //}

            #endregion

            #region iPad Auth

            try {

                GetAgent_ByKeyRp_Base _u = __repository.GetAgent_ByKey(new GetByAgentCodeIn_Base() { pAgentCodeIn = IVRAuthPerson.wAgentCodeIn });

                string _wCName = "";
                string _wAccountType = "";
                string _wLang = "";

                if (_u.wRecordCount > 0) {
                    _wCName = _u.wLst.FirstOrDefault().wCName;
                    _wAccountType = _u.wLst.FirstOrDefault().wAccountType;
                    _wLang = _u.wLst.FirstOrDefault().wLang1;
                }

                PostAgentPasswordActionRt _rt = new PostAgentPasswordActionRt();
                _rt.pSC_ON_OFF = false;
                _rt.pAgentCodeIn = __PageAgentType == "AGENT" || string.IsNullOrEmpty(__PageAgentType) ? __PageAgentCodeIn : IVRAuthPerson.wUpLvlAgentCodeIn;
                _rt.pAgentCodeIn_Auth = _rt.pAgentCodeIn == IVRAuthPerson.wAgentCodeIn ? "" : IVRAuthPerson.wAgentCodeIn;
                _rt.pRequestAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                _rt.pAgentCode = IVRAuthPerson.wAgentCode;
                _rt.pCName = _wCName;
                _rt.pGuid = IVRMethod == "TEL" ?
                        SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid :
                        SysInfo.CiscoIn != null ? SysInfo.CiscoIn.Guid :
                        SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid :
                        generatedGUID : //  CiscoOut, CiscoIn 都無 GUID
                        generatedGUID; // New GUID

                _rt.pExtIn = LoginInfo.TelExt;
                _rt.pExtOut = wExt;
                _rt.pTelNo = "";
                _rt.pCountryCode = "";
                _rt.pAction = _action;
                _rt.pAccountType = _wAccountType;
                _rt.pLanguage = _wLang;
                _rt.pVerifyDigits = "";//Func.GetVerifyDigits(IVRAuthPerson.wIVRPwd, 4, IVRType);
                _rt.pDevice = string.IsNullOrEmpty(pDevice) ? LoginInfo.wDevice : pDevice;
                _rt.pUpdBy = UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0);

                PostAgentPasswordActionRp _rp = new PostAgentPasswordActionRp();
                SC_SetRequestIDResult _requestLst = new SC_SetRequestIDResult();

                if (((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == 0 && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y") ||
                    ((SysInfo.mSysTable.Where(x => x.wItemCode == "IPAD3BO_URL_SC_ON_OFF" && x.wCompNo == LoginInfo.wCompNo && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y")) {
                    _rt.pSC_ON_OFF = true;
                }

                _rp = __IVRrepository.PostAgentPasswordAction(_rt);


                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        _requestLst = _rp._RequestIDLst.FirstOrDefault();


                        if (_rt.pGuid == "") {
                            SysInfo.CiscoAppIVR = null;
                            SysInfo.CiscoAppIVR = new CiscoModel() { Guid = _rp.Guid, AgentCodeIn = _rt.pRequestAgentCodeIn, AgentCode = IVRAuthPerson.wAgentCode_Display, AgentIVR = IVRAuthPerson.wIVRPwd, TargetAgentCodeIn = __PageAgentCodeIn, TelExt = LoginInfo.TelExt, Status = "1200", RequestID = _requestLst.wRequestID };
                        }

                        Messenger.Default.Send(new CiscoStatusMessage {
                            IsStatusMonitor = true,
                            IsHandled = true
                        });

                        RaisePropertyChanged("AllowAppIVRAction");

                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                }

            } catch (Exception ex) {
                MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
                return;
            }

            #endregion
        }

        //private void OnRedialCommand(object pRecord) {
        //    if (string.IsNullOrEmpty(wExt) || wExt == "0") {
        //        Edit();
        //        ShowMessage(DialogType.Caution, Lang.msgInfoIVRMissingTelExt);
        //        return;
        //    }

        //    if (pRecord is GetIVRAuthPersonResult) {
        //        GetIVRAuthPersonResult _authPerson = pRecord as GetIVRAuthPersonResult;

        //        try {
        //            string _tel = _authPerson.wTel;
        //            if (_tel.Contains("-"))
        //                _tel = _tel.Substring(_authPerson.wTel.IndexOf('-'), _authPerson.wTel.Length - _authPerson.wTel.IndexOf('-')).Replace("-", "");

        //            string _countryCode = _authPerson.wDialCode;
        //            if (string.IsNullOrEmpty(_countryCode)) {
        //                if (_authPerson.wTel.Contains("-")) {
        //                    _countryCode = _authPerson.wTel.Substring(0, _authPerson.wTel.IndexOf('-'));

        //                    if (_countryCode != null)
        //                        _countryCode = _countryCode.Replace("+", "");
        //                }
        //            }

        //            string _oldGuid = SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid : "";

        //            SetCiscoAPIRp _rp = __IVRrepository.SetAPIRedial(new SetAPIRedialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pOldGuid = _oldGuid, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel });

        //            if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
        //                //reset previous outcoming info as redial success
        //                SysInfo.CiscoOut = null;
        //                SysInfo.CiscoOut = new CiscoModel();
        //                IVRAuthPersonData.Where(w => w.wCiscoStatus.wGuid == _oldGuid).ToList().ForEach(fe => fe.wCiscoStatus = null);

        //                if (IVRAuthPerson != null) {
        //                    //If redial success, should be ringing
        //                    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = _rp.guid, wInOutType = CiscoInOutType.Out, wStatusCode = "1180", wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
        //                    CiscoOutStatus = Lang.txtProcess + Lang.txtDial + "(1180)";

        //                    SysInfo.CiscoOut.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoOutStatus + "\r\n" + SysInfo.CiscoOut.StatusHistory;
        //                }

        //                SysInfo.CiscoOut.Guid = _rp.guid;
        //                SysInfo.CiscoOut.TelExt = wExt;
        //                SysInfo.CiscoOut.AgentCodeIn = IVRAuthPerson.wAgentCodeIn;
        //                SysInfo.CiscoOut.AgentName = IVRAuthPerson.wCName;
        //                SysInfo.CiscoOut.CountryCode = IVRAuthPerson.wDialCode;
        //                SysInfo.CiscoOut.TelNo = IVRAuthPerson.wTel;
        //                SysInfo.CiscoOut.Status = "1180";

        //                RaisePropertyChanged("CurrentProcessingCiscoInfo");
        //                RaisePropertyChanged("AllowIVRAction");

        //                if (IVRAuthPerson != null)
        //                    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoOut.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoOut.Status, wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
        //                //ShowMessage(DialogType.Information, Lang.txtDialing + "(" + _authPerson.wTel + ")", 15);
        //            } else {
        //                string _errMsg = "";

        //                if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
        //                    _errMsg = "\r\n" + _rp.msg;

        //                if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
        //                    _errMsg += "\r\n" + _rp.data.error;

        //                MessageBox.Show(Lang.txtDial + Lang.msgErrFail + "(" + _authPerson.wTel + ")" + _errMsg);
        //            }
        //        } catch (Exception ex) {
        //            MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
        //        }
        //    }
        //}

        private void OnSFPwdResetCommand() {
            StartedSFPwdReset = true;
            PinVerify();
        }

        private void OnPinVerifyCommand() {
            StartedSFPwdReset = false;
            PinVerify();
        }

        private bool PinVerify() {
            bool _isSuccess = true;

            if (!SysInfo.SignalRConnected) {
                ShowMessage(DialogType.Warning, Lang.glabal_msgRetryForSignalRDisconnected);
                return false;
            }

            string _curGuid = "";
            bool _isAPPS = false;

            if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                _curGuid = SysInfo.CiscoOut.Guid;
                _isAPPS = SysInfo.CiscoOut.IsAppSIP;
            } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                _curGuid = SysInfo.CiscoIn.Guid;
                _isAPPS = SysInfo.CiscoIn.IsAppSIP;
            } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                _curGuid = SysInfo.CiscoIOU.Guid;
                _isAPPS = SysInfo.CiscoIOU.IsAppSIP;
            }


            if (string.IsNullOrEmpty(_curGuid)) {
                ShowMessage(DialogType.Warning, Lang.txtNo + Lang.txtDial + Lang.txtConnected);
                return false;
            }

            if (IVRAuthPerson is GetIVRAuthPersonResult) {
                GetIVRAuthPersonResult _authPerson = IVRAuthPerson as GetIVRAuthPersonResult;

                try {

                    string _tel = _authPerson.wTel;
                    //_tel = null; //demo Only For demo2018-08-10 16:09
                    if (_tel.Contains("-"))
                        _tel = _tel.Substring(_authPerson.wTel.IndexOf('-'), _authPerson.wTel.Length - _authPerson.wTel.IndexOf('-')).Replace("-", "");

                    string _countryCode = _authPerson.wDialCode;
                    if (string.IsNullOrEmpty(_countryCode)) {
                        if (_authPerson.wTel.Contains("-")) {
                            _countryCode = _authPerson.wTel.Substring(0, _authPerson.wTel.IndexOf('-'));

                            if (_countryCode != null)
                                _countryCode = _countryCode.Replace("+", "");
                        }
                    }

                    /*
                       MD 國語 = zh-CH
                       EN 英語 = en
                       CN 廣東話 = zh-HK
                       JP 日語 = jp
                       KR 韓語 = kr
                       TH 泰語 = thb
                       VN 越南語 = vn
                   */
                    string _lang = wIVRLang == "MD" ? "zh-CN"
                                : wIVRLang == "EN" ? "en"
                                : wIVRLang == "KR" ? "kr"
                                : wIVRLang == "JP" ? "jp"
                                : wIVRLang == "TH" ? "th"
                                : wIVRLang == "VN" ? "vn"
                                : "zh-HK";

                    StartedPINVerify = true;

                    SetCiscoAPIRp _rp;
                    if (IsEnabledIVRAPPSIP && _isAPPS) {
                        _rp = __IVRrepository.SetAPIPinVerify(new SetAPIPinVerifyRt() { bMainCompNo = LoginInfo.wCompMainNo, pGuid = _curGuid, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pLang = _lang, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pAppCode = IVRAuthPerson.wAppCode });
                    } else {
                        _rp = __IVRrepository.SetAPIPinVerify(new SetAPIPinVerifyRt() { bMainCompNo = LoginInfo.wCompMainNo, pGuid = _curGuid, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pLang = _lang, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel });
                    }

                    if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
                        if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid))
                            SysInfo.CiscoOut.IsWaitingIVR = true;
                        else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid))
                            SysInfo.CiscoIn.IsWaitingIVR = true;
                        else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid))
                            SysInfo.CiscoIOU.IsWaitingIVR = true;
                        //ShowMessage(DialogType.Information, Lang.txtDialing + "(" + _authPerson.wTel + ")", 15);
                    } else {
                        string _errMsg = "";

                        if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                            _errMsg = "\r\n" + _rp.msg;

                        if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                            _errMsg += "\r\n" + _rp.data.error;

                        MessageBox.Show(Lang.txtStartIVRProcess + Lang.msgErrFail + "(" + _authPerson.wTel + ")" + _errMsg);
                        _isSuccess = false;
                    }
                } catch (Exception ex) {
                    MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
                    _isSuccess = false;
                } finally {
                    StartedPINVerify = false;
                }
            }

            if (!SysInfo.IsTelB) {
                OnAppAuthCommand();
            }

            return _isSuccess;
        }


        private void OnPinResetCommand() {
            if (!SysInfo.SignalRConnected) {
                ShowMessage(DialogType.Warning, Lang.glabal_msgRetryForSignalRDisconnected);
                return;
            }

            Check_ActionCodeProcess("FIRST_SET_PWD", null);
        }

        private void OnPinUpdateCommand() {
            if (!SysInfo.SignalRConnected) {
                ShowMessage(DialogType.Warning, Lang.glabal_msgRetryForSignalRDisconnected);
                return;
            }

            Check_ActionCodeProcess("RESET_PWD", null);
        }

        private async void Load_IVRAuthPerson() {
            try {
                GetIVRAuthPersonRp _rp = __repository.GetIVRAuthPerson(new GetIVRAuthPersonRt() { pAgentCodeIn = __PageAgentCodeIn });
                if (_rp.wRecordCount > 0 && _rp.wLst != null) {
                    _rp.wLst.ToList().ForEach(e => {
                        e.wIVRMethod = IVRMethod;
                        e.wCName = e.wGrpSeq == 1 ? e.wCName : "";
                        //e.wAgentCode = e.wGrpSeq == 1 ? e.wAgentCode : "";
                        e.wType = e.wGrpSeq == 1 ? e.wType : "";
                    });

                    if ((AllowCiscoIVR == "Y" || IsIVRQueue == "Y") && IVRType != IVRType.CHECKING_PWD)
                        IVRAuthPersonData = new ObservableCollection<GetIVRAuthPersonResult>(_rp.wLst.Where(q => q.wAgentCodeIn == __PageAgentCodeIn));
                    else
                        IVRAuthPersonData = new ObservableCollection<GetIVRAuthPersonResult>(_rp.wLst);

                    if (IsEnabledIVRAPPSIP) {
                        if (IVRAuthPersonData != null && IVRAuthPersonData.Count > 0) {
                            List<GetApiLookUpRtModel> _apiLookUpModelLst = new List<GetApiLookUpRtModel>();
                            foreach (GetIVRAuthPersonResult temp in IVRAuthPersonData) {
                                GetApiLookUpRtModel _model = new GetApiLookUpRtModel() {
                                    wAgentCodeIn = temp.wAgentCodeIn,
                                    wDialCode = temp.wDialCode,
                                    wTel = temp.wTel
                                };
                                _apiLookUpModelLst.Add(_model);
                            }
                            GetApiLookUpRp _apiLookRp = await __IVRrepository.GetApiLookUp(new GetApiLookUpRt() {
                                pDataLst = _apiLookUpModelLst.ToArray()
                            });

                            if (_apiLookRp.msg == "OK") {
                                if (_apiLookRp.wLst != null && _apiLookRp.wLst.Count() > 0) {
                                    for (int i = 0; i < _apiLookRp.wLst.Count(); i++) {
                                        if (i < IVRAuthPersonData.Count) {
                                            IVRAuthPersonData[i].wAppSIPStatus = _apiLookRp.wLst[i].wStatus;
                                        }
                                    }
                                }

                            } else {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _apiLookRp.msg);
                            }
                        }
                    }

                    if (IVRType == IVRType.CALL_AGENT_IOU && IVRAuthPersonData.Count() > 0) {
                        await LoadIOUDtl();


                    }

                    bool _ciscoOutConnected = false;
                    bool _ciscoInConnected = false;
                    bool _ciscoIOUConnected = false;

                    //CiscoOut has higher priority
                    if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoOut.AgentCodeIn)) {
                        if (SysInfo.CiscoOut.Status == "1200") {
                            _ciscoOutConnected = true;
                        }
                    } else if ((SysInfo.CiscoOut == null || string.IsNullOrEmpty(SysInfo.CiscoOut.Guid))
                          && SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIn.AgentCodeIn)) {
                        if (SysInfo.CiscoIn.Status == "1200") {
                            _ciscoInConnected = true;
                        }
                    } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid) && !string.IsNullOrEmpty(SysInfo.CiscoIOU.AgentCodeIn)) {
                        if (SysInfo.CiscoIOU.Status == "1200") {
                            _ciscoIOUConnected = true;
                        }
                    }

                    //OP#21393,加入網絡撥號功能及APPS狀態
                    if (IsEnabledIVRAPPSIP) {
                        if (_ciscoOutConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn && ((q.wDialCode == SysInfo.CiscoOut.CountryCode && q.wTel == "+" + SysInfo.CiscoOut.CountryCode + "-" + SysInfo.CiscoOut.TelNo) || q.wSIPNumber == SysInfo.CiscoOut.TelNo)).FirstOrDefault();//OP#21393,加入網絡撥號功能及APPS狀態
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else if (_ciscoInConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn && ((q.wDialCode == SysInfo.CiscoIn.CountryCode && q.wTel == "+" + SysInfo.CiscoIn.CountryCode + "-" + SysInfo.CiscoIn.TelNo) || q.wSIPNumber == SysInfo.CiscoIn.TelNo)).FirstOrDefault();//OP#21393,加入網絡撥號功能及APPS狀態
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else if (_ciscoIOUConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoIOU.AgentCodeIn && ((q.wDialCode == SysInfo.CiscoIOU.CountryCode && q.wTel == "+" + SysInfo.CiscoIOU.CountryCode + "-" + SysInfo.CiscoIOU.TelNo) || q.wSIPNumber == SysInfo.CiscoIOU.TelNo)).FirstOrDefault();//OP#21393,加入網絡撥號功能及APPS狀態
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == __PageAgentCodeIn).FirstOrDefault();
                    } else {
                        if (_ciscoOutConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn && q.wDialCode == SysInfo.CiscoOut.CountryCode && q.wTel == "+" + SysInfo.CiscoOut.CountryCode + "-" + SysInfo.CiscoOut.TelNo).FirstOrDefault();
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else if (_ciscoInConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn && q.wDialCode == SysInfo.CiscoIn.CountryCode && q.wTel == "+" + SysInfo.CiscoIn.CountryCode + "-" + SysInfo.CiscoIn.TelNo).FirstOrDefault();
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else if (_ciscoIOUConnected) {
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == SysInfo.CiscoIOU.AgentCodeIn && q.wDialCode == SysInfo.CiscoIOU.CountryCode && q.wTel == "+" + SysInfo.CiscoIOU.CountryCode + "-" + SysInfo.CiscoIOU.TelNo).FirstOrDefault();
                            if (IVRAuthPerson == null) {
                                MessageBox.Show(Lang.global_txtAgent + Lang.txtNo + Lang.txtConnected + Lang.txtPhone);
                            }
                        } else
                            IVRAuthPerson = IVRAuthPersonData.Where(q => q.wAgentCodeIn == __PageAgentCodeIn).FirstOrDefault();
                    }

                    if (ParamIn != null && ((Model.ActionByModel)ParamIn).FunctionCd == "IVRACTIONVERIFYREQUEST") {
                        if (!string.IsNullOrEmpty(((Model.ActionByModel)ParamIn).pIVRLang)) {
                            wIVRLang = ((Model.ActionByModel)ParamIn).pIVRLang;
                        }
                        if (AllowCiscoIVRVerify == "Y" && AllowIVRAction) {
                            OnPinVerifyCommand();//行動語音要自動call一下IVR
                        }
                    }

                    if (__PageIsV2) {
                        LoadAppsCheck(__PageAgentCodeIn);
                    }
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + ex.Message);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "BYPASS") {
                SysInfo.IVR = new IVRModel();

                ((Model.ActionByModel)ParamIn).pAuthID = UpdateAuthRid ?? 0;
                ((Model.ActionByModel)ParamIn).pToken = __wToken;
                ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.BYPASS;

                PopupClose(true);
            }

            if (pActionType == "FIRST_SET_PWD" || pActionType == "RESET_PWD") {
                if (AllowCiscoIVR != "Y" || (AllowCiscoIVR == "Y" && IVRMethod == "LIVE")) {
                    if (Set_AgentIVRPassword()) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        if (IsIVRQueue == "Y") {
                            __tmpData.rollexSave = 'Y';
                            if (VisIVR == Visibility.Visible)
                                Set_IVR_Queue(__tmpData, 'U');
                        }

                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0)); ;
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        PopupClose(true);
                        return;
                    }
                }
            }

            if (AllowCiscoIVR == "Y" && (pActionType == "FIRST_SET_PWD" || pActionType == "RESET_PWD")) {
                string _curGuid = "";
                bool _isAPPS = false;

                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    _curGuid = SysInfo.CiscoOut.Guid;
                    _isAPPS = SysInfo.CiscoOut.IsAppSIP;
                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    _curGuid = SysInfo.CiscoIn.Guid;
                    _isAPPS = SysInfo.CiscoIn.IsAppSIP;
                } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                    _curGuid = SysInfo.CiscoIOU.Guid;
                    _isAPPS = SysInfo.CiscoIOU.IsAppSIP;
                }

                if (string.IsNullOrEmpty(_curGuid)) {
                    ShowMessage(DialogType.Warning, Lang.txtNo + Lang.txtDial + Lang.txtConnected);
                    return;
                }

                if (IVRAuthPerson is GetIVRAuthPersonResult) {
                    GetIVRAuthPersonResult _authPerson = IVRAuthPerson as GetIVRAuthPersonResult;

                    try {
                        string _tel = _authPerson.wTel;
                        if (_tel.Contains("-"))
                            _tel = _tel.Substring(_authPerson.wTel.IndexOf('-'), _authPerson.wTel.Length - _authPerson.wTel.IndexOf('-')).Replace("-", "");

                        string _countryCode = _authPerson.wDialCode;
                        if (string.IsNullOrEmpty(_countryCode)) {
                            if (_authPerson.wTel.Contains("-")) {
                                _countryCode = _authPerson.wTel.Substring(0, _authPerson.wTel.IndexOf('-'));

                                if (_countryCode != null)
                                    _countryCode = _countryCode.Replace("+", "");
                            }
                        }

                        /*
                            MD 國語 = zh-CH
                            EN 英語 = en
                            CN 廣東話 = zh-HK
                            JP 日語 = jp
                            KR 韓語 = kr
                            TH 泰語 = th
                            VN 越南語 = vn
                        */
                        string _lang = wIVRLang == "MD" ? "zh-CN"
                                    : wIVRLang == "EN" ? "en"
                                    : wIVRLang == "KR" ? "kr"
                                    : wIVRLang == "JP" ? "jp"
                                    : wIVRLang == "TH" ? "th"
                                    : wIVRLang == "VN" ? "vn"
                                    : "zh-HK";

                        StartedPINReset = true;

                        SetCiscoAPIRp _rp;
                        if (IsEnabledIVRAPPSIP && _isAPPS) {
                            _rp = __IVRrepository.SetAPIPinReset(new SetAPIPinResetRt() { bMainCompNo = LoginInfo.wCompMainNo, pGuid = _curGuid, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pLang = _lang, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = "", pTel = IVRAuthPerson.wSIPNumber, pType = pActionType == "FIRST_SET_PWD" ? "RESET" : "UPDATE", pAppCode = IVRAuthPerson.wAppCode });
                        } else {
                            _rp = __IVRrepository.SetAPIPinReset(new SetAPIPinResetRt() { bMainCompNo = LoginInfo.wCompMainNo, pGuid = _curGuid, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pLang = _lang, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _countryCode, pTel = _tel, pType = pActionType == "FIRST_SET_PWD" ? "RESET" : "UPDATE" });
                        }


                        if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
                            //ShowMessage(DialogType.Information, Lang.txtDialing + "(" + _authPerson.wTel + ")", 15);
                        } else {
                            string _errMsg = "";

                            if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                                _errMsg = "\r\n" + _rp.msg;

                            if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                                _errMsg += "\r\n" + _rp.data.error;

                            MessageBox.Show(Lang.global_btnChangeIVRPwd + Lang.msgErrFail + "(" + _authPerson.wTel + ")" + _errMsg);
                        }
                    } catch (Exception ex) {
                        MessageBox.Show(string.Concat(Lang.global_msgError, ex.Message));
                    } finally {
                        StartedPINReset = false;
                    }
                }
            }

            if (pActionType == "SEARCH_SECRET") {
                IsTelMask = false;
            }


            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        private bool Set_AgentIVRPassword() {
            try {
                GetAgent_ByKeyRp_Base _u = __repository.GetAgent_ByKey(new GetByAgentCodeIn_Base() { pAgentCodeIn = IVRAuthPerson.wAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    _u.wLst.FirstOrDefault().wIVRPwd = __NewIVRPW;
                    _u.wLst.FirstOrDefault().wUpdBy = UpdateUserRid;
                    _u.wLst.FirstOrDefault().wAuthBy = UpdateAuthRid;

                    SetAgentRp_Base _s = __repository.SetAgent(new SetAgentRt_Base() { pAgentData = _u.wLst, bActionType = 'U' });
                    if (_s.ErrCode == 0) {
                        return true;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail);
                        return false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail);
                    return false;
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + ex.Message);
                return false;
            }
        }

        private bool Set_IVR(GetPasswordByTokenResult pIVRData, char pActionType) {
            List<GetPasswordByTokenResult> _IVRData = new List<GetPasswordByTokenResult>();
            if (pActionType == 'I') {
                //Check Ext
                if (string.IsNullOrEmpty(wExt) || wExt == "0") {
                    Edit();
                    ShowMessage(DialogType.Caution, Lang.msgInfoIVRMissingTelExt);
                    return false;
                }

                //insert New
                _IVRData.Add(new GetPasswordByTokenResult() {
                    rollexAgentCodeIn = IVRAuthPerson.wAgentCodeIn,
                    rollexEventStatus = "-1",
                    event_success = "-1",
                    rollexEventTelExt = wExt,
                    rollexEventToken = __wToken,
                    rollexEventType = ((Model.ActionByModel)ParamIn).IVRType.ToString(),
                    rollexFailCount = 0,
                    rollexLang = wIVRLang
                });
                __InsertedIVR = true;
            } else {
                //Update
                _IVRData.Add(pIVRData);
            }

            try {
                Setdb_ivr1_bufferRp _u = __IVRrepository.Setdb_ivr1_buffer(new Setdb_ivr1_bufferRt() {
                    bActionType = pActionType,
                    pIVRData = _IVRData.ToArray()
                });

                if (_u.ErrCode == 0) {
                    return true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                    PopupClose(false);
                    return false;
                }
            } catch (System.Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
                PopupClose(false);
                return false;
            }
        }

        private bool Set_IVR_Queue(GetPasswordByToken_QueueResult pIVRData, char pActionType, int ptrialCount = 1) {
            List<GetPasswordByToken_QueueResult> _IVRData = new List<GetPasswordByToken_QueueResult>();
            if (pActionType == 'I') {
                //Check Ext
                if (string.IsNullOrEmpty(wExt) || wExt == "0") {
                    Edit();
                    ShowMessage(DialogType.Caution, Lang.msgInfoIVRMissingTelExt);
                    return false;
                }

                //insert New
                _IVRData.Add(new GetPasswordByToken_QueueResult() {
                    rowid = 0,
                    agentCodeIn = IVRAuthPerson.wAgentCodeIn,
                    eventStatus = "-1",
                    eventTelExt = wExt,
                    eventToken = __wToken,
                    eventType = ((Model.ActionByModel)ParamIn).IVRType.ToString(),
                    trialCount = ptrialCount,
                    eventLang = wIVRLang,
                    createDate = DateTime.UtcNow.AddHours(8).ToString("yyyyMMdd"),
                    createTime = DateTime.UtcNow.AddHours(8).ToString("HHmmss"),
                    agentIdentity = IVRAuthPerson.wType + ", " + IVRAuthPerson.wCName
                });
                __InsertedIVR = true;
            } else {
                //Update
                _IVRData.Add(pIVRData);
            }

            try {
                Setdb_ivr_queueRp _u = __IVRrepository.Setdb_ivr_queue(new Setdb_ivr_queueRt() {
                    bActionType = pActionType,
                    pIVRData = _IVRData.ToArray()
                });

                if (_u.ErrCode == 0) {
                    return true;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                    PopupClose(false);
                    return false;
                }
            } catch (System.Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
                PopupClose(false);
                return false;
            }
        }

        private bool NeedCheck_IVRPWD_And_NotMatch() {
            bool _rtn = false;
            if ((SysInfo.mSysTable.Where(x => x.wItemCode == "IS_MUST_CHANGE_IVR" && x.wCompNo == 0 && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y" && IVRAuthPerson != null) {
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt;
                if (!string.IsNullOrEmpty(IVRAuthPerson.wIVRPwd) && (!Check_PWDFormat(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd)))) {
                    _rtn = true;
                }
            }
            return _rtn;
        }

        private bool Check_PWDFormat(string pwd) {
            if (CheckStringAllDigital(pwd) && pwd.Length > 5 && pwd.Length < 11) {
                return true;
            }
            return false;
        }

        private bool CheckStringAllDigital(string pData) {
            Regex _reg = new Regex("^[0-9]+$");
            return _reg.IsMatch(pData);
        }

        private async void OnCiscoStatusMessage(CiscoStatusMessage pMessage) {
            if (pMessage.IsHandled)
                return;

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            if ((SysInfo.CiscoIn != null && SysInfo.CiscoIn.LatestUpdateStatusTime != null && pMessage.Guid == SysInfo.CiscoIn.Guid && pMessage.StatusDateTime <= SysInfo.CiscoIn.LatestUpdateStatusTime)
                || (SysInfo.CiscoOut != null && SysInfo.CiscoOut.LatestUpdateStatusTime != null && pMessage.Guid == SysInfo.CiscoOut.Guid && pMessage.StatusDateTime <= SysInfo.CiscoOut.LatestUpdateStatusTime)
                || (SysInfo.CiscoIOU != null && SysInfo.CiscoIOU.LatestUpdateStatusTime != null && pMessage.Guid == SysInfo.CiscoIOU.Guid && pMessage.StatusDateTime <= SysInfo.CiscoIOU.LatestUpdateStatusTime)
                )
                return;

            bool _isCallIn = false;
            bool _isCallOut = false;
            bool _isCallIOU = false;

            if (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid) {
                CiscoOutStatus = (pMessage.Message ?? "") + (!string.IsNullOrEmpty(pMessage.Status) ? ("(" + pMessage.Status + ")") : "");
                CiscoOutStatusCode = pMessage.Status;

                if (pMessage.Status == "2000")
                    MessageBox.Show(CiscoOutStatus);

                SysInfo.CiscoOut.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoOutStatus + "\r\n" + SysInfo.CiscoOut.StatusHistory;
                RaisePropertyChanged("IsCiscoStarted");

                if (IVRAuthPerson != null)
                    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoOut.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = pMessage.Status, wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };

                _isCallOut = true;
            } else if (SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid) {
                string _displayStr = (pMessage.Message ?? "") + (!string.IsNullOrEmpty(pMessage.Status) ? ("(" + pMessage.Status + ")") : "");
                ShowMessage(DialogType.Information, _displayStr, 15);

                SysInfo.CiscoIn.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + _displayStr + "\r\n" + SysInfo.CiscoIn.StatusHistory;
                RaisePropertyChanged("IsCiscoStarted");

                _isCallIn = true;
            } else if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
                CiscoIOUStatus = (pMessage.Message ?? "") + (!string.IsNullOrEmpty(pMessage.Status) ? ("(" + pMessage.Status + ")") : "");
                CiscoIOUStatusCode = pMessage.Status;

                if (pMessage.Status == "2000")
                    MessageBox.Show(CiscoIOUStatus);

                SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoIOUStatus + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
                RaisePropertyChanged("IsCiscoStarted");

                if (IVRAuthPerson != null)
                    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIOU.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = pMessage.Status, wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };

                _isCallIOU = true;
            }

            if (SysInfo.CiscoIn != null) {
                if (SysInfo.CiscoIn.Guid == pMessage.Guid && !string.IsNullOrEmpty(pMessage.Guid)) {
                    if (pMessage.Status == "1180"           //撥號已準備
                        || pMessage.Status == "1190"        //正在撥號至客戶
                        || pMessage.Status == "1200"        //已接通客戶

                        || pMessage.Status == "0002"        //等待核對戶主認証密碼輸入
                        || pMessage.Status == "0003"        //等待修改戶主認証密碼輸入
                        || pMessage.Status == "0004"        //戶主認証密碼修改失敗
                        || pMessage.Status == "0006"        //戶主認証密碼核對失敗
                        || pMessage.Status == "0010"        //更改認証密碼-- 等待戶主輸入舊密碼
                        || pMessage.Status == "0011"        //更改認証密碼-- 等待戶主輸入新密碼
                        || pMessage.Status == "0012"        //更改認証密碼-- 舊密碼不正確
                        || pMessage.Status == "0014"        //更改認証密碼-- 新密碼不正確

                        || pMessage.Status == "2001"        //戶主沒有按入 # 號
                        || pMessage.Status == "2002"        //戶主沒有輸入認証密碼
                        || pMessage.Status == "2003"        //戶主按入了 * 號
                        || pMessage.Status == "2004"        //戶主按入認証密碼長度少於4個數字
                        || pMessage.Status == "2005"        //戶主按入認証密碼長度大於6個數字

                        || pMessage.Status == "3001")       //密碼輸入不相同
                        {
                        SysInfo.CiscoIn.Status = pMessage.Status;
                    } else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功                        
                        SysInfo.CiscoIn.Status = "1200";    //已接通客戶           
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0));
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        PopupClose(true);
                    } else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0));
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        if (__NeedForceUpdateIVRPwd_Check == true && SysInfo.CiscoIn.IsPassReset == true) {
                            pMessage.Status = "0007";    //如果force update password, 又success, then 當認証成功
                        } else {
                            SysInfo.CiscoIn.Status = "1200";    //已接通客戶                        
                            PopupClose(true);
                        }
                    } else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                        AlertWrongPWDMsg(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd));
                        //Do nothing
                    } else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        SysInfo.CiscoIn.Status = "1200";    //已接通客戶
                    } else {
                        SysInfo.CiscoIn = null;

                        //Use CiscoOut status if it exists
                        if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid) && IVRAuthPerson != null)
                            IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoOut.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoOut.Status, wAgentCodeIn = SysInfo.CiscoOut.AgentCodeIn };
                        else if (IVRAuthPerson != null) {
                            IVRAuthPerson.wCiscoStatus = null;
                        }

                        RaisePropertyChanged("CurrentProcessingCiscoInfo");
                    }

                    if (SysInfo.CiscoIn != null)
                        SysInfo.CiscoIn.LatestUpdateStatusTime = pMessage.StatusDateTime;
                }
            }

            if (SysInfo.CiscoOut != null) {
                if (SysInfo.CiscoOut.Guid == pMessage.Guid && !string.IsNullOrEmpty(pMessage.Guid)) {
                    if (pMessage.Status == "1180"           //撥號已準備
                        || pMessage.Status == "1190"        //正在撥號至客戶
                        || pMessage.Status == "1200"        //已接通客戶

                        || pMessage.Status == "0002"        //等待核對戶主認証密碼輸入
                        || pMessage.Status == "0003"        //等待修改戶主認証密碼輸入
                        || pMessage.Status == "0004"        //戶主認証密碼修改失敗
                        || pMessage.Status == "0006"        //戶主認証密碼核對失敗

                        || pMessage.Status == "0010"        //更改認証密碼-- 等待戶主輸入舊密碼
                        || pMessage.Status == "0011"        //更改認証密碼-- 等待戶主輸入新密碼
                        || pMessage.Status == "0012"        //更改認証密碼-- 舊密碼不正確
                        || pMessage.Status == "0014"        //更改認証密碼-- 新密碼不正確

                        || pMessage.Status == "2001"        //戶主沒有按入 # 號
                        || pMessage.Status == "2002"        //戶主沒有輸入認証密碼
                        || pMessage.Status == "2003"        //戶主按入了 * 號
                        || pMessage.Status == "2004"        //戶主按入認証密碼長度少於4個數字
                        || pMessage.Status == "2005"        //戶主按入認証密碼長度大於6個數字

                        || pMessage.Status == "3001")       //密碼輸入不相同
                        {
                        SysInfo.CiscoOut.Status = pMessage.Status;
                    } else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        SysInfo.CiscoOut.Status = "1200";   //已接通客戶           
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0)); ;
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        PopupClose(true);
                    } else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0));
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        if (__NeedForceUpdateIVRPwd_Check == true && SysInfo.CiscoOut.IsPassReset == true) {
                            pMessage.Status = "0007";    //如果force update password, 又success, then 當認証成功
                        } else {
                            SysInfo.CiscoOut.Status = "1200";    //已接通客戶                        
                            PopupClose(true);
                        }
                    } else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                        AlertWrongPWDMsg(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd));
                        //Do nothing
                    } else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        SysInfo.CiscoOut.Status = "1200";    //已接通客戶                        
                    } else {
                        SysInfo.CiscoOut = null;

                        //use income extension if exists
                        if (IVRAuthPerson != null && SysInfo.CiscoIn != null)
                            IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIn.Guid, wInOutType = CiscoInOutType.In, wStatusCode = SysInfo.CiscoIn.Status, wAgentCodeIn = SysInfo.CiscoIn.AgentCodeIn };
                        else if (IVRAuthPerson != null) {
                            IVRAuthPerson.wCiscoStatus = null;
                        }

                        RaisePropertyChanged("CurrentProcessingCiscoInfo");
                    }

                    if (SysInfo.CiscoOut != null)
                        SysInfo.CiscoOut.LatestUpdateStatusTime = pMessage.StatusDateTime;

                    if (pMessage.Status == "1190") {
                        if (IVRType == IVRType.CALL_AGENT)
                            base.PopupClose();
                    }
                }
            }

            if (SysInfo.CiscoAppIVR != null) {
                if (SysInfo.CiscoAppIVR.Guid == pMessage.Guid && !string.IsNullOrEmpty(pMessage.Guid)) {
                    if (pMessage.Status == "1180"           //撥號已準備
                        || pMessage.Status == "1190"        //正在撥號至客戶
                        || pMessage.Status == "1200"        //已接通客戶

                        || pMessage.Status == "0002"        //等待核對戶主認証密碼輸入
                        || pMessage.Status == "0003"        //等待修改戶主認証密碼輸入
                                                            //|| pMessage.Status == "0004"        //戶主認証密碼修改失敗
                                                            //|| pMessage.Status == "0006"        //戶主認証密碼核對失敗

                        || pMessage.Status == "0010"        //更改認証密碼-- 等待戶主輸入舊密碼
                        || pMessage.Status == "0011"        //更改認証密碼-- 等待戶主輸入新密碼
                                                            //|| pMessage.Status == "0012"        //更改認証密碼-- 舊密碼不正確
                                                            //|| pMessage.Status == "0014"        //更改認証密碼-- 新密碼不正確

                        //|| pMessage.Status == "2001"        //戶主沒有按入 # 號
                        //|| pMessage.Status == "2002"        //戶主沒有輸入認証密碼
                        //|| pMessage.Status == "2003"        //戶主按入了 * 號
                        //|| pMessage.Status == "2004"        //戶主按入認証密碼長度少於4個數字
                        //|| pMessage.Status == "2005"        //戶主按入認証密碼長度大於6個數字

                        //|| pMessage.Status == "3001"        //密碼輸入不相同
                        ) {
                        SysInfo.CiscoAppIVR.Status = pMessage.Status;
                    } else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        SysInfo.CiscoAppIVR = null;
                        ShowMessage(DialogType.Information, pMessage.Message);
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0)); ;
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        PopupClose(true);
                    } else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0));
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        if (!SysInfo.CiscoAppIVR.IsPassReset) {
                            SysInfo.CiscoAppIVR = null;
                        }
                        ShowMessage(DialogType.Information, pMessage.Message);
                        PopupClose(true);
                    } else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                        AlertWrongPWDMsg(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd));
                        SysInfo.CiscoAppIVR.Status = pMessage.Status;
                        ShowMessage(DialogType.Information, pMessage.Message);
                        PopupClose(true);
                    } else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        SysInfo.CiscoAppIVR.Status = "1200";    //已接通客戶                        
                    } else if (pMessage.Status == "1000") {
                        SysInfo.CiscoAppIVR = null;
                        ShowMessage(DialogType.Information, pMessage.Message);
                    } else if (pMessage.Status == "9999") {
                        SysInfo.CiscoAppIVR = null;
                    }

                    if (SysInfo.CiscoAppIVR != null) {
                        if (SysInfo.CiscoAppIVR.LatestUpdateStatusTime == null || pMessage.StatusDateTime > SysInfo.CiscoAppIVR.LatestUpdateStatusTime)
                            SysInfo.CiscoAppIVR.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + (pMessage.Message ?? "") + "\r\n" + SysInfo.CiscoAppIVR.StatusHistory;

                        SysInfo.CiscoAppIVR.LatestUpdateStatusTime = pMessage.StatusDateTime;
                    }
                }
            }

            if (SysInfo.CiscoIOU != null) {
                if (SysInfo.CiscoIOU.Guid == pMessage.Guid && !string.IsNullOrEmpty(pMessage.Guid)) {

                    (from p in IOUDtlList
                     where p.wAgentCodeIn == SysInfo.CiscoIOU.AgentCodeIn
                     select p).ToList()
                                        .ForEach(
                                                x => {
                                                    x.wKey = SysInfo.CiscoIOU.Guid;
                                                    x.wStatus = SysInfo.CiscoIOU.Status;
                                                    x.RecordState = "U";
                                                });


                    await UpdateIOUDialDtl();

                    this.ParamOut = new ModelBase() {
                        bFunctionCd = this.FunctionCd,
                        bData = this.IOUDtlList.ToList()
                    };

                    if (pMessage.Status == "1180"           //撥號已準備
                        || pMessage.Status == "1190"        //正在撥號至客戶
                        || pMessage.Status == "1200"        //已接通客戶

                        || pMessage.Status == "0002"        //等待核對戶主認証密碼輸入
                        || pMessage.Status == "0003"        //等待修改戶主認証密碼輸入
                        || pMessage.Status == "0004"        //戶主認証密碼修改失敗
                        || pMessage.Status == "0006"        //戶主認証密碼核對失敗

                        || pMessage.Status == "0010"        //更改認証密碼-- 等待戶主輸入舊密碼
                        || pMessage.Status == "0011"        //更改認証密碼-- 等待戶主輸入新密碼
                        || pMessage.Status == "0012"        //更改認証密碼-- 舊密碼不正確
                        || pMessage.Status == "0014"        //更改認証密碼-- 新密碼不正確

                        || pMessage.Status == "2001"        //戶主沒有按入 # 號
                        || pMessage.Status == "2002"        //戶主沒有輸入認証密碼
                        || pMessage.Status == "2003"        //戶主按入了 * 號
                        || pMessage.Status == "2004"        //戶主按入認証密碼長度少於4個數字
                        || pMessage.Status == "2005"        //戶主按入認証密碼長度大於6個數字

                        || pMessage.Status == "3001")       //密碼輸入不相同
                        {
                        SysInfo.CiscoIOU.Status = pMessage.Status;
                    } else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0)); ;
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        PopupClose(true);
                    } else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        //SendChangedPwdSMS(__PageAgentCodeIn, UpdateUserRid ?? ((ParamIn != null) ? ((Model.ActionByModel)ParamIn).pUpdBy : 0));
                        SendChangedPwdSMS(__PageAgentCodeIn);
                        if (__NeedForceUpdateIVRPwd_Check == true && SysInfo.CiscoIn.IsPassReset == true) {
                            pMessage.Status = "0007";    //如果force update password, 又success, then 當認証成功
                        } else {
                            SysInfo.CiscoIOU.Status = "1200";    //已接通客戶    

                            PopupClose(true);
                        }
                    } else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                        AlertWrongPWDMsg(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd));
                        //Do nothing
                    } else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        SysInfo.CiscoIOU.Status = "1200";    //已接通客戶                        
                    } else {
                        SysInfo.CiscoIOU = null;

                        //use income extension if exists
                        if (IVRAuthPerson != null && SysInfo.CiscoIn != null)
                            IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIn.Guid, wInOutType = CiscoInOutType.In, wStatusCode = SysInfo.CiscoIn.Status, wAgentCodeIn = SysInfo.CiscoIn.AgentCodeIn };
                        else if (IVRAuthPerson != null) {
                            IVRAuthPerson.wCiscoStatus = null;
                        }

                        RaisePropertyChanged("CurrentProcessingCiscoInfo");
                    }

                    if (SysInfo.CiscoIOU != null)
                        SysInfo.CiscoIOU.LatestUpdateStatusTime = pMessage.StatusDateTime;


                    if (pMessage.Status == "1190") {

                        base.PopupClose();
                    }
                }
            }

            if (pMessage.Status == "0007" && (_isCallIn || _isCallOut || _isCallIOU)) { //Check PIN
                pMessage.Status = "1200";

                string _decryptedPIN = "";
                //細過30 為APPS 入IVR
                if (pMessage.PIN.Length > 30) {
                    using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
                        try {
                            string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
                            _rsa.FromXmlString(_pk);
                            byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(pMessage.PIN), false);
                            _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);
                        } catch (Exception ex) {
                            ShowMessage(DialogType.Error, Lang.msgErrIVRAuthFail + ": " + ex.Message);

                            if (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid) {
                                SysInfo.CiscoOut.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                                RaisePropertyChanged("IsCiscoStarted");
                            } else if (SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid) {
                                SysInfo.CiscoIn.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                                RaisePropertyChanged("IsCiscoStarted");
                            } else if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
                                SysInfo.CiscoIOU.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                                RaisePropertyChanged("IsCiscoStarted");
                            }

                            return;
                        }
                    }
                } else {
                    try {
                        _decryptedPIN = _symCrpt.Decrypt(pMessage.PIN);
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.msgErrIVRAuthFail + ": " + ex.Message);

                        if (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid) {
                            SysInfo.CiscoOut.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                            RaisePropertyChanged("IsCiscoStarted");
                        } else if (SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid) {
                            SysInfo.CiscoIn.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                            RaisePropertyChanged("IsCiscoStarted");
                        } else if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
                            SysInfo.CiscoIOU.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
                            RaisePropertyChanged("IsCiscoStarted");
                        }

                        return;
                    }
                }


                //    if ((IVRAuthPerson.wIVRPwd ?? "") == _symCrpt.Encrypt(_decryptedPIN)) {
                ((Model.ActionByModel)ParamIn).pToken = __wToken;
                ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.PASSED;
                ((Model.ActionByModel)ParamIn).pAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                ((Model.ActionByModel)ParamIn).pIVRpw = _symCrpt.Encrypt(_decryptedPIN);

                SysInfo.IVR = new IVRModel();
                SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                SysInfo.IVR.wAgentCodeIn = __PageAgentCodeIn;
                SysInfo.IVR.wCheckAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
                SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_decryptedPIN);
                SysInfo.IVR.wAgentCode_Display = IVRAuthPerson.wAgentCode_Display;

                GetIVRSuccessResult IVRSuccessData = new GetIVRSuccessResult();
                IVRSuccessData.wAgentCodeIn = __PageAgentCodeIn;
                IVRSuccessData.wUpdBy = ((Model.ActionByModel)ParamIn).pUpdBy;
                IVRSuccessData.wUpdDt = DateTime.UtcNow.AddHours(8);

                SetIVRSuccessRt _rt = new SetIVRSuccessRt();
                GetIVRSuccessResult[] _lst = new GetIVRSuccessResult[1];
                _lst[0] = IVRSuccessData;
                _rt.pLst = _lst;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bActionType = 'I';
                SetIVESuccess(_rt);

                ShowMessage(DialogType.Information, Lang.txtInfoIVRAuthSuccess);

                if (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid) {
                    SysInfo.CiscoOut.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.txtInfoIVRAuthSuccess + "\r\n" + SysInfo.CiscoOut.StatusHistory;
                    RaisePropertyChanged("IsCiscoStarted");
                } else if (SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid) {
                    SysInfo.CiscoIn.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.txtInfoIVRAuthSuccess + "\r\n" + SysInfo.CiscoIn.StatusHistory;
                    RaisePropertyChanged("IsCiscoStarted");
                } else if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
                    SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.txtInfoIVRAuthSuccess + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
                    RaisePropertyChanged("IsCiscoStarted");

                    this.ParamOut = new ModelBase() {
                        bFunctionCd = this.FunctionCd,
                        bGuid = ParamIn.bGuid,
                        bMsg = SysInfo.CiscoIOU.Status
                    };
                }

                if (StartedSFPwdReset) {
                    SetCiscoAPIRp _rp;

                    string _lang = wIVRLang == "MD" ? "zh-CN"
                                : wIVRLang == "EN" ? "en"
                                : wIVRLang == "KR" ? "kr"
                                : wIVRLang == "JP" ? "jp"
                                : wIVRLang == "TH" ? "th"
                                : wIVRLang == "VN" ? "vn"
                                : "zh-HK";

                    string _curGuid = "";
                    string _tel = "";
                    string _countryCode = "";

                    try {
                        if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                            _curGuid = SysInfo.CiscoOut.Guid;
                            _tel = SysInfo.CiscoOut.TelNo;
                            _countryCode = SysInfo.CiscoOut.CountryCode;
                        } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                            _curGuid = SysInfo.CiscoIn.Guid;
                            _tel = SysInfo.CiscoIn.TelNo;
                            _countryCode = SysInfo.CiscoIn.CountryCode;
                        } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                            _curGuid = SysInfo.CiscoIOU.Guid;
                            _tel = SysInfo.CiscoIOU.TelNo;
                            _countryCode = SysInfo.CiscoIOU.CountryCode;
                        }

                        if (string.IsNullOrEmpty(_tel) || string.IsNullOrEmpty(_countryCode)) {
                            if (IVRAuthPerson is GetIVRAuthPersonResult) {
                                GetIVRAuthPersonResult _authPerson = IVRAuthPerson as GetIVRAuthPersonResult;
                                _tel = _authPerson.wTel;
                                _countryCode = _authPerson.wDialCode;
                            }
                        }

                        if (!string.IsNullOrEmpty(_tel) && !string.IsNullOrEmpty(_countryCode)) {
                            _rp = __IVRrepository.SetAPIOtp(new SetAPIOtpRt() { bMainCompNo = LoginInfo.wCompMainNo, pGuid = _curGuid, pAgentCodeIn = IVRAuthPerson.wAgentCodeIn, pLang = _lang, pDialCode = _countryCode, pTel = _tel });

                            if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg == "OK") {
                                MessageBox.Show($"OTP {Lang.txtAlready + Lang.txtSend}");
                            } else {
                                string _errMsg = "";

                                if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                                    _errMsg = "\r\n" + _rp.msg;

                                if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                                    _errMsg += "\r\n" + _rp.data.error;

                                MessageBox.Show($"OTP {Lang.txtSend + Lang.msgErrFail}({_errMsg})");
                            }
                        } else {
                            MessageBox.Show("SF" + Lang.txtResetPwd + Lang.msgErrFail + $"({(string.IsNullOrEmpty(_tel) ? (Lang.txtTel + Lang.global_txtNotObtained) : (Lang.txtTel + Lang.global_txtNotObtained))})");
                        }
                    } catch (Exception ex) {

                    } finally {
                        StartedSFPwdReset = false;
                    }
                }

                MessageBox.Show(Lang.txtInfoIVRAuthSuccess);

                PopupClose(true);
            }
            // }
            //else if (pMessage.Status == "0001") { //Reset PIN
            //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //    _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            //    if (string.IsNullOrEmpty(pMessage.PIN)) {
            //        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
            //        return;
            //    }
            //    if (!Check_PWDFormat(pMessage.PIN)) {
            //        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
            //        return;
            //    }

            //    __NewIVRPW = _symCrpt.Encrypt(pMessage.PIN);

            //    Check_ActionCodeProcess("RESET_PIN", null);
            //}

            if ((SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid))
                || (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid))
                || (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)))
                CiscoCurrTelExt = Lang.txtCiscoExt + "(" + pMessage.TelExt + ")";
            else
                CiscoCurrTelExt = "";

            RaisePropertyChanged("AllowIVRAction");
            RaisePropertyChanged("AllowSFPwdResetAction");
            RaisePropertyChanged("AllowRestartIVRAction");
            RaisePropertyChanged("AllowAppIVRAction");
        }

        private void OnCiscoDataMessage(CiscoDataMessage pMessage) {
            if (pMessage.IsHandled) {
                RaisePropertyChanged("CurrentProcessingCiscoInfo");
                RaisePropertyChanged("AllowIVRAction");
                RaisePropertyChanged("AllowSFPwdResetAction");
                RaisePropertyChanged("AllowRestartIVRAction");
            }
        }

        private void SendSMS(string pOneTimePassword, long pRequestID) {
            var _data = IVRAuthPerson;
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = __PageAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_ONETIME_PW;
            _smsModel.pTelNo = IVRAuthPerson.wTel;
            _smsModel.pResult = pOneTimePassword;
            _smsModel.RowID = pRequestID;
            _smsModel.MainCompNo = LoginInfo.wCompNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);

            string _disableOTP = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_DISABLE_RM_OTP" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            if (_disableOTP != "Y") {
                BaseSetSMS(smsModelList);
                if (IVRAuthPerson.wTel.Contains("+86-"))
                    SetOneTimePassword("86", IVRAuthPerson.wTel.Replace("+86-", ""), __PageAgentCodeIn, pOneTimePassword, pRequestID);
            }
        }

        private async void SetApiAuthDone(SetApiAuthDoneRt pRt) {
            try {
                SetApiAuthDoneRp _rp = await __IVRrepository.SetApiAuthDoneAsync(pRt);
                string msg = _rp.msg;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Concat(Lang.global_msgError, ex.Message));
            }
        }

        private void OnVIP3BOAuthCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.CONTINUE, bFunctionCd = ViewModelCode.DEVICESELECTOR, bType = "" };
            CreatePopup(typeof(PopupDeviceSelectorView), "", _param, true, ActionType.CONTINUE);
        }

        private void OnAppVIP3BOAuthCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.CONTINUE, bFunctionCd = ViewModelCode.DEVICESELECTOR, bType = "APPS" };
            CreatePopup(typeof(PopupDeviceSelectorView), "", _param, true, ActionType.CONTINUE);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == "DEVICESELECTOR") {
                    DeviceModel _data = (DeviceModel)pRtn.bData;

                    if (pRtn.bType == "APPS") {
                        OnAppIpad3BOAuthCommand(_data.wDeviceID);
                    } else {
                        OnIpad3BOAuthCommand(_data.wDeviceID);
                    }
                }

            }
        }

        private void AlertWrongPWDMsg(string pPwd) {
            if (!Check_PWDFormat(pPwd)) {
                ShowDialogMessage(Lang.MsgAccountPasswordWrongFormat, DialogType.Confirm);
                //ShowDialogMessage("ABC", DialogType.Information);

            }
        }

        private async void LoadAppsCheck(string pAgentCodeIn) {
            if (__PageIsV2) {
                CheckAgentIVRResultModel CheckAgentIVRResult = new CheckAgentIVRResultModel();

                CheckAgentIVRResult = await GetAgentMobileStatus(pAgentCodeIn);

                if (CheckAgentIVRResult.data != null && CheckAgentIVRResult.data.Count > 0) {
                    foreach (GetIVRAuthPersonResult item in IVRAuthPersonData) {
                        if (CheckAgentIVRResult.data.Where(x => x.agent_code_in.Equals(item.wAgentCodeIn) && x.tel.Equals(item.wTel) && x.status.Equals("A")).Any()) {
                            item.wHasAppCheck = true;
                        }

                    }


                }

            }
        }

        private async Task LoadIOUDtl() {

            GetIOUDialDtlRp rtn = new GetIOUDialDtlRp();
            rtn = await __repository.GetIOUDialDtlAsync(new GetByRowIdRt_Base() {
                RowID = LoginInfo.wIOUCallingList_RowID
            });

            if (rtn != null && rtn.wLst.Count() > 0) {
                this.IOUDtlList = new ObservableCollection<GetIOUDialDtlResult>(rtn.wLst);
            }
        }


        private async Task UpdateIOUDialDtl() {


            SetIOUDialRp _rtn = new SetIOUDialRp();
            SetIOUDialRt rt = new SetIOUDialRt() {
                pHdrData = new ObservableCollection<GetIOUDialResult>().ToArray(),
                pDtlData = IOUDtlList.Where(x => x.RecordState == "U").ToArray()

            };
            _rtn = await __repository.SetIOUDialAsync(rt);

        }

        private void OnCancelPopUp() {
            if (IVRType == IVRType.CALL_AGENT_IOU) {
                this.ParamOut = new ModelBase() {
                    bFunctionCd = this.FunctionCd,
                    bData = this.IOUDtlList.ToList()
                };
                PopupClose(true);
            } else
                PopupClose(false);
        }

        private void OnShowTel() {

            SearchStr = "IVR - 電話號碼";
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() { });
            SearchStr = "";

        }

        #endregion Function
    }
}