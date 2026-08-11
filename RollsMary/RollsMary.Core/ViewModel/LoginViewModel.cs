
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Diagnostics;
using System.Globalization;
using System.Linq;
using System.Net.NetworkInformation;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {

    public class LoginViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<LoginViewModel>(TypeKey);
        }

        public string DomainName;
        public string DomainID;

        private string __registryCageValue = "";
        private string __registryFixCurrCodeValue = "";
        private string __registryIsCounterValue = "";
        private string __settingFilePath = AppDomain.CurrentDomain.BaseDirectory + "setting.xml";
        private const string __registryEndPoint = "ENDPOINT";
        private const string __registryCage = "CAGECODEIN";
        private const string __registryFixCurrCode = "FIXCURRCODE";
        private const string __registryIsCounter = "ISCOUNTER";

        //private Service.CoreRepository _repository = new Service.CoreRepository();
        private string __enableRegisterCore = "";
        private string __telSysPrefixCode = "";

        private bool __autoUpdateOn = true;

        private string __updateClientFolder = "";
        private Process __myProcess = new Process();

        private Service.ICoreRepository __repository;

        public LoginViewModel(Service.ICoreRepository pRepository) {
            SysInfo.STR_ENDPOINT = App.GetWebConfigValue("EndPointAddress");
            SysInfo.CRM_STR_ENDPOINT = App.GetWebConfigValue("CRM_EndPointAddress");
            SysInfo.OP_STR_ENDPOINT = App.GetWebConfigValue("OP_EndPointAddress");

            SysInfo.USE_HTTPS = App.GetWebConfigValue("UseHttps") == "true";

            __updateClientFolder = App.GetWebConfigValue("UpdateClientFolder");

            string _appLang = string.IsNullOrEmpty(App.GetWebConfigValue("AppLang")) ? "zh-TW" : App.GetWebConfigValue("AppLang");

            Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(_appLang);
            Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(_appLang);

            if (App.GetWebConfigValue("AutoUpdateOn") == "False")
                __autoUpdateOn = false;

            __repository = pRepository;
            ApplicationUpdateChecker.CoreRepository = pRepository;

            IsBusy = false;

            SysInfo.ApplicationPath = System.Windows.Forms.Application.StartupPath + "\\";

            try {
                SysInfo.SysVer = App.GetSysVersionString();

                //僅為Dev操作時方便，經手人會從App.config自動讀取，有設置以下Key的會自動加上.
                string _IsAutoInputActionForDev = App.GetWebConfigValue("IsAutoInputActionForDev");
                SysInfo.IsAutoInputActionForDev = (_IsAutoInputActionForDev == "true") ? true : false;
                if (SysInfo.IsAutoInputActionForDev) {
                    SysInfo.AutoInputActionForDev = App.GetWebConfigValue("AutoInputActionForDev");
                    SysInfo.AutoInputActionAUTHForDev = App.GetWebConfigValue("AutoInputActionAUTHForDev");
                }
                //end  經手人會從App.config自動讀取

                AppTitle = ConstantString.APP_TITLE + " Ver#: " + SysInfo.SysVer;

                LoadRegister();
                GetCompany_UserControl();
                GetSysTable();

                if (BaseIsTelB) {
                    _appLang = "zh-SG";
                    Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(_appLang);
                    Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(_appLang);

                }

                GetAddressList();
                Task task = new Task(() => { ProcessStartUp(); });
                task.Start();

                LoginInfo.wLoginGuid = GenGuid("LOG");

                isVisPassword = Visibility.Collapsed;
                isVisUserID = Visibility.Collapsed;
                LoadDomain();
                GetCurrList();
                GetSysAvailableCurrencyList();
                GetLookup();
                GetLoginInfo(-1, "", -1, "", "", DateTime.MinValue, "", 0, false, LoginInfo.wIsOffline);
                GetDeviceIdentityMapping();
                GetCreditDaySet();
                GetSMSDisplayTypeList();
            } catch (Exception ex) {
                IsBusy = false;
                txtErrMsg = Lang.global_msgConnectTimeOut;
                VisErrLogin = Visibility.Visible;
                VisReconnect = Visibility.Visible;
                AllowLogin = false;
            }

            // Auto Login when application first startup, registry ready, and selected domain
            // consider to put in mSysTable
            if (AllowLogin && !SysInfo.IsCloseAndReLogin && (DomainName.ToLower() == "suncity-group" || DomainName.ToLower() == "acs")) {
                OnLoginCommand();
            }

            // Drill / demo: App.config DrillAutoLogin=true 时跳过手输登录
            TryDrillAutoLogin();
        }

        /// <summary>
        /// 演练自动登录：读取 App.config
        /// DrillAutoLogin / DrillUser / DrillPassword / DrillCompNo / DrillCageCodeIn
        /// </summary>
        private void TryDrillAutoLogin() {
            try {
                string _on = (App.GetWebConfigValue("DrillAutoLogin") ?? "").Trim();
                if (!string.Equals(_on, "true", StringComparison.OrdinalIgnoreCase)
                    && !string.Equals(_on, "Y", StringComparison.OrdinalIgnoreCase)
                    && _on != "1") {
                    return;
                }
                if (SysInfo.IsCloseAndReLogin) {
                    return;
                }

                string _user = App.GetWebConfigValue("DrillUser");
                string _pass = App.GetWebConfigValue("DrillPassword");
                string _compStr = App.GetWebConfigValue("DrillCompNo");
                string _cage = App.GetWebConfigValue("DrillCageCodeIn");

                if (string.IsNullOrWhiteSpace(_user) || string.IsNullOrWhiteSpace(_pass)) {
                    return;
                }

                int _comp = 10;
                int.TryParse(_compStr, out _comp);
                if (_comp <= 0) {
                    _comp = 10;
                }

                // 未注册 Cage 时也允许登录
                AllowLogin = true;
                DomainName = "";
                DomainID = "";
                wUserID = _user.Trim();
                wPass = _pass;
                isVisUserID = Visibility.Visible;
                isVisUserIDTips = Visibility.Collapsed;
                isVisPassword = Visibility.Visible;
                isVisPasswordTips = Visibility.Collapsed;

                if (!string.IsNullOrWhiteSpace(_cage)) {
                    wCageCodeIn = _cage.Trim();
                } else if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                    var _row = SysInfo.UcCompany.FirstOrDefault(c => c.wCompNo == _comp)
                        ?? SysInfo.UcCompany.FirstOrDefault();
                    if (_row != null && !string.IsNullOrEmpty(_row.wCageCodeIn)) {
                        wCageCodeIn = _row.wCageCodeIn;
                    }
                }
                if (wCompNo <= 0) {
                    wCompNo = _comp;
                }

                OnLoginCommand();
            } catch (Exception ex) {
                AllowLogin = true;
                txtErrMsg = "DrillAutoLogin failed: " + ex.Message;
                VisErrLogin = Visibility.Visible;
            }
        }

        private void OnReconnectCommand() {
            IsBusy = true;
            VisReconnect = Visibility.Collapsed;
            VisErrLogin = Visibility.Collapsed;

            try {
                GetLookup();
                GetCompany_UserControl();
                GetLoginInfo(-1, "", -1, "", "", DateTime.MinValue, "", 0, false, LoginInfo.wIsOffline);
                GetSysTable();
                GetDepartment();
                GetCRMDBLookup();
                GetCreditDaySet();
                GetAddressList();
                AllowLogin = true;
            } catch (Exception ex) {
                txtErrMsg = Lang.global_msgConnectTimeOut;
                VisErrLogin = Visibility.Visible;
                VisReconnect = Visibility.Visible;
                AllowLogin = false;
            }
            IsBusy = false;
        }

        /*

        #region LDAP

        public string path {
            get { return __path; }
            set { Set(() => path, ref __path, value); }
        }

        private ActiveDirectoryUserInfo GetUserInfo(string username, string password, string userToQuery) {
            if (username == null) {
                throw new ArgumentNullException("username");
            } else if (username != GetCurrentWindowsUserName() &&
                  string.IsNullOrEmpty(password)) {
                throw new ArgumentNullException("password");
            } else if (userToQuery == null) {
                throw new ArgumentNullException("userToQuery");
            }

            ActiveDirectoryUserInfo userInfo = new ActiveDirectoryUserInfo();
            string ldap = string.Concat("LDAP://", GetDomainFullName(GetDomainName(username)));

            try {
                __directory = new DirectoryEntry();

                //if ((string.IsNullOrEmpty(password)) || (wPass == "********" && DomainName != ""))
                //{
                __directory = new DirectoryEntry(ldap);
                //}
                //else
                //{
                //    directory = new DirectoryEntry(ldap, username, password);
                //}
                if (__directory.Guid != null)
                    __domainGuid = __directory.Guid.ToString();

                using (__directory) {
                    using (var searcher = new DirectorySearcher(__directory, string.Format("(&(ObjectCategory=Person)(ObjectClass=User)(SamAccountName={0}))", DomainID), new[] { "CN", "SamAccountName", "DistinguishedName", "DisplayName", "MemberOf", "Mail" })) {
                        var result = searcher.FindOne();
                        if (result == null) {
                            throw new Exception();
                        }

                        userInfo.UserName = userToQuery;
                        userInfo.FullName = result.Properties["CN"].Cast<string>().FirstOrDefault();
                        userInfo.AccountName = result.Properties["SamAccountName"].Cast<string>().FirstOrDefault();
                        userInfo.DistinguishedName = GetPropertyValue(result.Properties["DistinguishedName"].Cast<string>().FirstOrDefault());
                        userInfo.DisplayName = result.Properties["DisplayName"].Cast<string>().FirstOrDefault();
                        userInfo.Groups = result.Properties["MemberOf"].OfType<string>().Select(item => GetPropertyValue(item)).OrderBy(item => item).ToArray();
                        userInfo.EmailAddresses = result.Properties["Mail"].OfType<string>().OrderBy(item => item).ToArray();
                    }
                }

                return userInfo;
            } catch (Exception e) {
                return null;
            }
        }

        public SecureString CreatePassword(string password) {
            if (password == null) {
                return null;
            }

            var secure = new SecureString();
            password.ToList().ForEach(item => secure.AppendChar(item));
            secure.MakeReadOnly();
            return secure;
        }

        private string GetPropertyValue(string property) {
            if (property == null) {
                return null;
            }
            return Regex.Match(property, "^CN=(?<PropertyName>.+?),", RegexOptions.IgnoreCase | RegexOptions.Singleline).Groups["PropertyName"].Value;
        }

        private string GetCurrentWindowsUserName() {
            try {
                var identity = WindowsIdentity.GetCurrent();

                if (identity.IsAnonymous ||
                  identity.IsGuest ||
                  !identity.IsAuthenticated) {
                    throw new SecurityException();
                }

                return identity.Name;
            } catch {
                return null;
            }
        }

        private string[] SplitDomainNameAndUserName(string username) {
            Match match;
            if ((match = Regex.Match(username ?? string.Empty, @"^(?<DomainName>([a-z0-9\-_]+))[\\]+(?<UserName>.*)$", RegexOptions.IgnoreCase | RegexOptions.Singleline)).Success) {
                return new[] { match.Groups["DomainName"].Value, match.Groups["UserName"].Value };
            } else {
                return new[] { DomainName, username };
            }
        }

        private string GetDomainName(string username) {
            return SplitDomainNameAndUserName(username).First();
        }

        public string GetDomainFullName(string friendlyName) {
            try {
                var context = new DirectoryContext(DirectoryContextType.Domain, friendlyName);

                using (var domain = Domain.GetDomain(context)) {
                    return domain.Name;
                }
            } catch {
                return null;
            }
        }

        private string GetUserName(string username) {
            return SplitDomainNameAndUserName(username).Last();
        }

        #endregion LDAP

        */

        private string __appTitle = ConstantString.APP_TITLE;

        public string AppTitle {
            get { return __appTitle; }
            set { Set(() => AppTitle, ref __appTitle, value); }
        }

        private string __appVer;

        public string AppVer {
            get { return __appVer; }
            set { Set(() => AppVer, ref __appVer, value); }
        }

        private string _wCageCodeIn;

        public string wCageCodeIn {
            get { return _wCageCodeIn; }
            set {
                Set(() => wCageCodeIn, ref _wCageCodeIn, value);
                RaisePropertyChanged("CurrCodeResult");
                wCompNo = SysInfo.UcCompany.Where(c => c.wCageCodeIn == wCageCodeIn).Select(s => s.wCompNo).FirstOrDefault();
                wLoctionGrp = CompanyResult.Where(c => c.wCageCodeIn == wCageCodeIn).Select(s => s.wLocationGrp).FirstOrDefault();
                GetServiceCounter();
                if (_ServiceCounter != null) BindServiceCounter = _ServiceCounter.Where(q => q.wRollexCompNo == wCompNo).ToList();
                //if (BindServiceCounter.Any()) {
                //    wServiceCounterRid = BindServiceCounter.Select(q => q.RowID).FirstOrDefault();
                //}
                RaisePropertyChanged("wCurrCode");
            }
        }

        private string _wLoctionGrp;
        public string wLoctionGrp {
            get { return _wLoctionGrp; }
            set {
                Set(() => wLoctionGrp, ref _wLoctionGrp, value);
            }
        }

        private int _wCompNo;

        public int wCompNo {
            get { return _wCompNo; }
            set {
                Set(() => wCompNo, ref _wCompNo, value);
            }
        }

        private Int64 _wServiceCounterRid = -1;

        public Int64 wServiceCounterRid {
            get { return _wServiceCounterRid; }
            set {
                Set(() => wServiceCounterRid, ref _wServiceCounterRid, value);
                LoginInfo.wServiceCounterRid = value;
            }
        }

        //三寶ID
        private string __wDevice = "";
        public string wDevice {
            get { return __wDevice; }
            set {
                Set(() => wDevice, ref __wDevice, value);
                LoginInfo.wDevice = value;
            }
        }

        private bool _isRegistryEnable;

        public bool isRegistryEnable {
            get { return _isRegistryEnable; }

            set { Set(() => isRegistryEnable, ref _isRegistryEnable, value); }
        }


        public string SysEnableCRM {
            get {
                return
                  SysInfo.mSysTable.Where(q => q.wItemCode == "IS_ENABLE_CRM").Select(q => q.wValue).FirstOrDefault();
            }
        }

        public string _wUserID;

        public string wUserID {
            get { return _wUserID; }
            set {
                Set(() => wUserID, ref _wUserID, value);
            }
        }

        private string _wPass;

        public string wPass {
            get { return _wPass; }
            set {
                if (!ReferenceEquals(_wPass, value)) {
                    _wPass = value;
                    RaisePropertyChanged("wPass");
                }
            }
        }

        private bool _wIsCounter;

        public bool wIsCounter {
            get { return _wIsCounter; }
            set {
                Set(() => wIsCounter, ref _wIsCounter, value);
            }
        }

        private bool __allowLogin = false;

        public bool AllowLogin {
            get { return __allowLogin; }
            set {
                Set(() => AllowLogin, ref __allowLogin, value);
            }
        }

        private string _wCurrCode;

        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private string _wEnableRegisterCore;

        public string wEnableRegisterCore {
            get { return _wEnableRegisterCore; }
            set {
                Set(() => wEnableRegisterCore, ref _wEnableRegisterCore, value);
            }
        }

        private string __txtErrMsg = Lang.msgErrLoginFailed;

        public string txtErrMsg {
            get { return __txtErrMsg; }
            set { Set(() => txtErrMsg, ref __txtErrMsg, value); }
        }

        private string __ciscoTelExtIn = "";

        public string CiscoTelExtIn {
            get { return __ciscoTelExtIn; }
            set {
                Set(() => CiscoTelExtIn, ref __ciscoTelExtIn, value);
                LoginInfo.TelExt = (string.IsNullOrEmpty(value) ? value : __telSysPrefixCode + value);
            }
        }

        private string __ciscoTelExtOut = "";

        public string CiscoTelExtOut {
            get { return __ciscoTelExtOut; }
            set {
                Set(() => CiscoTelExtOut, ref __ciscoTelExtOut, value);

                int _extOut = -1;

                if (!int.TryParse(value, out _extOut)) {
                    _extOut = -1;
                }

                if (_extOut > 0) {

                    if (BaseIsTelB) {
                        LoginInfo.wExt = __telSysPrefixCode.ToString() + value.ToString();
                    } else {
                        LoginInfo.wExt = int.Parse(__telSysPrefixCode + _extOut.ToString()).ToString();
                    }


                }
            }
        }




        public List<Option> LocationResult {
            get {
                return Share.Global.OptionLst.LocationLst.OptionsAll;
            }
        }

        public List<UcCompanyModel> _CompanyResult;

        public List<UcCompanyModel> CompanyResult {
            get {
                return _CompanyResult;
            }
            set { Set(() => CompanyResult, ref _CompanyResult, value); }
        }

        public List<GetServiceCounterResult> _ServiceCounter = new List<GetServiceCounterResult>();
        public List<GetServiceCounterResult> _BindServiceCounter = new List<GetServiceCounterResult>();
        public List<GetServiceCounterResult> BindServiceCounter {
            get {
                return _BindServiceCounter;
            }
            set {
                Set(() => BindServiceCounter, ref _BindServiceCounter, value);
                LoginInfo.wServiceCounterRegionCd = value.Where(q => q.RowID == wServiceCounterRid).Select(q => q.wRegion).FirstOrDefault();
                RaisePropertyChanged("wServiceCounterRid");
            }
        }

        public List<Option> CurrCodeResult {
            get {
                if (SysInfo.UcCompany.Where(c => c.wCageCodeIn == wCageCodeIn).Any() && !string.IsNullOrEmpty(wCageCodeIn)) {
                    //wCurrCode = Share.Global.SysInfo.UcCompany.Where(c => c.wCompNo == wCompNo).FirstOrDefault().wCurrCode;
                    wCurrCode = __registryFixCurrCodeValue ?? "";
                    return Share.Global.OptionLst.CurrCodeLst.OptionsAll.Where(q => (SysInfo.UcCompany.Where(c => c.wCageCodeIn == wCageCodeIn).Select(s => s.wCurrCodeAvailable).FirstOrDefault() ?? "").Contains(q.Key)).ToList();
                } else {
                    return null;
                }
            }
        }

        private Visibility _isVisPasswordTips = Visibility.Visible;

        public Visibility isVisPasswordTips {
            get { return _isVisPasswordTips; }
            set { Set(() => isVisPasswordTips, ref _isVisPasswordTips, value); }
        }

        private Visibility _isVisUserID = Visibility.Visible;

        public Visibility isVisUserID {
            get { return _isVisUserID; }
            set { Set(() => isVisUserID, ref _isVisUserID, value); }
        }

        private Visibility _isVisUserIDTips = Visibility.Visible;

        public Visibility isVisUserIDTips {
            get { return _isVisUserIDTips; }
            set { Set(() => isVisUserIDTips, ref _isVisUserIDTips, value); }
        }

        private Visibility _isVisPassword = Visibility.Visible;

        public Visibility isVisPassword {
            get { return _isVisPassword; }
            set { Set(() => isVisPassword, ref _isVisPassword, value); }
        }

        private Visibility _VisCurrCode = Visibility.Visible;

        public Visibility VisCurrCode {
            get { return _VisCurrCode; }
            set { Set(() => VisCurrCode, ref _VisCurrCode, value); }
        }

        private Visibility _VisRegistry = Visibility.Visible;

        public Visibility VisRegistry {
            get { return _VisRegistry; }
            set { Set(() => VisRegistry, ref _VisRegistry, value); }
        }

        private Visibility _VisErrLogin = Visibility.Collapsed;

        public Visibility VisErrLogin {
            get { return _VisErrLogin; }
            set { Set(() => VisErrLogin, ref _VisErrLogin, value); }
        }

        private Visibility __VisReconnect = Visibility.Collapsed;

        public Visibility VisReconnect {
            get { return __VisReconnect; }
            set { Set(() => VisReconnect, ref __VisReconnect, value); }
        }

        private ICommand _registerCommand;
        private ICommand _cancelRegisterCommand;
        private ICommand _loginCommand;
        private ICommand _resetCommand;
        private ICommand _foucusPasswordCommand;
        private ICommand _foucusUserIDCommand;
        private ICommand _lostUserIDCommand;
        private ICommand _lostPasswordCommand;
        private ICommand _enableRegisterCommand;

        //private ICommand EnableRegisterCommand {
        //    get { return _enableRegisterCommand ?? (_enableRegisterCommand = new RelayCommand(OnEnableRegisterCommand)); }
        //}
        public ICommand EnableRegisterCommand {
            get {
                if (_enableRegisterCommand == null)
                    _enableRegisterCommand = new RelayCommand(OnEnableRegisterCommand);
                return _enableRegisterCommand;
            }
        }

        public ICommand FoucusPasswordCommand {
            get { return _foucusPasswordCommand ?? (_foucusPasswordCommand = new RelayCommand(OnFoucusPasswordCommand)); }
        }

        public ICommand FoucusUserIDCommand {
            get { return _foucusUserIDCommand ?? (_foucusUserIDCommand = new RelayCommand(OnFoucusUserIDCommand)); }
        }

        public ICommand LostUserIDCommand {
            get { return _lostUserIDCommand ?? (_lostUserIDCommand = new RelayCommand(OnLostUserIDCommand)); }
        }

        public ICommand LostPasswordCommand {
            get { return _lostPasswordCommand ?? (_lostPasswordCommand = new RelayCommand(OnLostPasswordCommand)); }
        }

        public ICommand LoginCommand {
            get { return _loginCommand ?? (_loginCommand = new RelayCommand(OnLoginCommand)); }
        }

        public ICommand ResetCommand {
            get { return _resetCommand ?? (_resetCommand = new RelayCommand(OnResetCommand)); }
        }

        public ICommand RegisterCommand {
            get { return _registerCommand ?? (_registerCommand = new RelayCommand(OnRegisterCommand)); }
        }

        public ICommand CancelRegisterCommand {
            get { return _cancelRegisterCommand ?? (_cancelRegisterCommand = new RelayCommand(OnCancelRegisterCommand)); }
        }

        private ICommand __ReconnectCommand;

        public ICommand ReconnectCommand {
            get { return __ReconnectCommand ?? (__ReconnectCommand = new RelayCommand(OnReconnectCommand)); }
        }

        protected void LoadDomain() {
            DomainName = Environment.UserDomainName;
            DomainID = Environment.UserName;

            LoginInfo.wMachineName = Environment.MachineName;
            try {
                LoginInfo.wCurrentIp = Utils.GetLocalIPAddress();
            } catch { }
            if (!string.IsNullOrEmpty(DomainName) && !string.IsNullOrEmpty(DomainID)) {
                wUserID = DomainID;
                isVisUserIDTips = Visibility.Collapsed;
                isVisUserID = Visibility.Visible;
                isVisPasswordTips = Visibility.Collapsed;
                isVisPassword = Visibility.Visible;
                wPass = "********";
            }
        }

        protected void LoadRegister() {
            try {
                //Read xml setting
                WPFClientSetting _setting = Utils.GetClientSetting(SysInfo.STR_ENDPOINT);
                __registryCageValue = _setting.CageCodeIn;
                __registryFixCurrCodeValue = _setting.MainCurrCode;
                __registryIsCounterValue = _setting.IsCounter;

                // Check has first login setting or not
                if (!string.IsNullOrEmpty(__registryCageValue) || !string.IsNullOrEmpty(__registryFixCurrCodeValue)) {
                    VisRegistry = Visibility.Collapsed;

                    if (__registryIsCounterValue == "Y")
                        wIsCounter = true;
                    else
                        wIsCounter = false;

                    LoginInfo.wMainCurrCode = __registryFixCurrCodeValue;
                    LoginInfo.wCurrCode = __registryFixCurrCodeValue;
                    LoginInfo.wCageCodeIn = __registryCageValue;
                    LoginInfo.wCageMainCodeIn = __registryCageValue;
                    LoginInfo.wCounterMain = "1";
                    LoginInfo.wCounter = "1";
                    LoginInfo.wServiceCounterRid = wServiceCounterRid = _setting.CRMCounterRid;
                    LoginInfo.wDevice = wDevice = _setting.wDevice;
                    CiscoTelExtOut = _setting.TelExtNo.ToString();
                    VisRegistry = Visibility.Collapsed;
                    AllowLogin = true;
                } else {
                    isRegistryEnable = true;
                    AllowLogin = false;
                }
            } catch (Exception) {
                isRegistryEnable = true;
            }
        }

        private void OnEnableRegisterCommand() {
            RaisePropertyChanged("wEnableRegisterCore");
            if (wEnableRegisterCore == ("#" + __enableRegisterCore + "#")) {
                VisRegistry = Visibility.Visible;
            }
        }

        private void OnFoucusUserIDCommand() {
            isVisUserID = Visibility.Visible;
            isVisUserIDTips = Visibility.Collapsed;
        }

        private void OnLostUserIDCommand() {
            if (wUserID == "") {
                isVisUserID = Visibility.Collapsed;
                isVisUserIDTips = Visibility.Visible;
            }
        }

        private void OnFoucusPasswordCommand() {
            isVisPasswordTips = Visibility.Collapsed;
            isVisPassword = Visibility.Visible;
        }

        private void OnLostPasswordCommand() {
            if (wPass == "") {
                isVisPassword = Visibility.Collapsed;
                isVisPasswordTips = Visibility.Visible;
            }
        }

        private async void OnLoginCommand() {
            if (AllowLogin) {
                AllowLogin = false;
                if (wUserID != Environment.UserName)
                    DomainName = "";

                UserLoginRt _rt = new UserLoginRt() {
                    pUser = wUserID,
                    pPassword = wPass,
                    pCompNo = wCompNo,
                    pDomain = DomainName//,
                                        //pDomainGuid = domainGuid
                };
                try {
                    IsBusy = true;
                    LoginRp _rtn = await __repository.ProcessLogin(_rt);
                    if (_rtn.ProcessLogin != null) {
                        if (_rtn.ProcessLogin.wSuccess.ToString() == "Y") {

                            VisErrLogin = Visibility.Collapsed;
                            LoginInfo.wCageCodeIn = wCageCodeIn;
                            LoginInfo.wCageMainCodeIn = wCageCodeIn;
                            LoginInfo.wUserRid = _rtn.ProcessLogin.wUsrRid;
                            LoginInfo.wCompNo = wCompNo;
                            LoginInfo.wCompMainNo = wCompNo;
                            LoginInfo.wIsOffline = false;
                            SearchStr = SysInfo.SysVer;
                            await SetUserEnquiryLog(UserEnquiryType.USER, "Login");

                            SysInfo.IsTouchDevice = Utils.GetConfigValue("IsTouchDevice") == "Y"; //Utils.HasTouchInput();

                            GetLoginInfo(LoginInfo.wCompMainNo, LoginInfo.wCageMainCodeIn, wCompNo, wCageCodeIn, LoginInfo.wLineGrp, DateTime.MinValue, null, (long)_rtn.ProcessLogin.wUsrRid, true, LoginInfo.wIsOffline);

                            //System.Uri _uri = new System.Uri("MainWindow.xaml", System.UriKind.Relative);
                            //Application.LoadComponent(this, _uri);
                            //App.LoadComponent(this,_uri);
                        } else {
                            AllowLogin = true;
                            txtErrMsg = Lang.msgErrLoginFailed;
                            VisErrLogin = Visibility.Visible;
                            IsBusy = false;
                        }
                    } else {
                        AllowLogin = true;
                        txtErrMsg = Lang.msgErrLoginFailed;
                        VisErrLogin = Visibility.Visible;
                        IsBusy = false;
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, Lang.msgErrLoginFailed + "\n" + ex.Message);
                    AllowLogin = true;
                    IsBusy = false;
                }
            }
        }

        public static string SHA1(string code) {
            string _salt = Lang.wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            return _hash.Encrypt(code);
        }

        private void OnResetCommand() {
            if (wEnableRegisterCore == ("#" + __enableRegisterCore + "#")) {
                VisRegistry = Visibility.Visible;
                wEnableRegisterCore = "";
            } else {
                wUserID = "";
                wPass = "";
            }
        }

        private void OnRegisterCommand() {
            isRegistryEnable = false;
            VisRegistry = Visibility.Collapsed;
            AllowLogin = true;

            WriteSettingXML();
            GetServiceCounter();

            NetworkInterface[] nics = NetworkInterface.GetAllNetworkInterfaces();
            string _deviceID = string.Empty;
            foreach (NetworkInterface adapter in nics) {
                if (_deviceID == string.Empty) {
                    _deviceID = adapter.GetPhysicalAddress().ToString();
                }
            }

            if (string.IsNullOrEmpty(_deviceID))
                _deviceID = Environment.MachineName;

            SetDeviceIdentityMappingRt _rt = new SetDeviceIdentityMappingRt() {
                pDataList = new List<GetDeviceIdentityMappingResult>() { new GetDeviceIdentityMappingResult() { wDeviceID = _deviceID, wIdentity = CiscoTelExtIn, wType = "CISCO" } }.ToArray()
            };

            __repository.SetDeviceIdentityMapping(_rt);
        }

        private void OnCancelRegisterCommand() {
            isRegistryEnable = true;
            AllowLogin = false;
        }

        private void GetLoginInfo(int pCompMainNo, string pCageMainCodeIn, int pCompNo, string pCageCodeIn,
            string pLineGrp, DateTime pAdj_Date, string pAdj_Shift, long pUsrRid, bool isLogined, bool isOffline) {
            GetLoginInfoRt _rt = new GetLoginInfoRt() {
                wCompMainNo = pCompMainNo,
                wCageMainCodeIn = pCageMainCodeIn,
                wCompNo = pCompNo,
                wCageCodeIn = pCageCodeIn,
                wLineGrp = pLineGrp,
                wAdj_Date = null,
                wAdj_Shift = pAdj_Shift,
                wUsrRid = pUsrRid
            };
            if (!string.IsNullOrEmpty(__registryFixCurrCodeValue))
                LoginInfo.wIsMultCurrCode = "N";
            else
                LoginInfo.wIsMultCurrCode = "Y";
            GetLoginInfoRp _rtn = __repository.GetLoginInfo(_rt);
            if (_rtn.mLoginInfo != null) {
                LoginInfo.wCName = _rtn.mLoginInfo.wCName;
                LoginInfo.wUserId = _rtn.mLoginInfo.wUserId;
                LoginInfo.wCageCName = _rtn.mLoginInfo.wCageCName;
                LoginInfo.wCageCode = _rtn.mLoginInfo.wCageCode;
                LoginInfo.wCageMainCName = _rtn.mLoginInfo.wCageMainCName;
                LoginInfo.wCompMainNo = _rtn.mLoginInfo.wCompMainNo;
                LoginInfo.wCageMainCodeIn = _rtn.mLoginInfo.wCageMainCodeIn;
                LoginInfo.wCompCName = _rtn.mLoginInfo.wCompCName;
                LoginInfo.wCompNo = _rtn.mLoginInfo.wCompNo;
                LoginInfo.wCounter = _rtn.mLoginInfo.wCounter;
                LoginInfo.wCurrCode = string.IsNullOrEmpty(wCurrCode) ? _rtn.mLoginInfo.wCurrCode : wCurrCode;
                LoginInfo.wCurrCName = _rtn.mLoginInfo.wCurrCName;
                LoginInfo.wLineGrp = _rtn.mLoginInfo.wUserLineGrp;
                LoginInfo.wLineGrpCompCName = _rtn.mLoginInfo.wLineGrpCompCName;
                LoginInfo.wLineGrpCompEName = _rtn.mLoginInfo.wLineGrpCompEName;
                LoginInfo.wLocation = _rtn.mLoginInfo.wLocation;
                LoginInfo.wLocationName = _rtn.mLoginInfo.wLocationName;

                LoginInfo.wUsrSysLang = _rtn.mLoginInfo.wUsrSysLang;
                LoginInfo.wPrintoutLang = _rtn.mLoginInfo.wUsrSysLang;

                LoginInfo.wInputShift = _rtn.mLoginInfo.wInputShift;
                LoginInfo.wInputDate = _rtn.mLoginInfo.wInputDate;
                LoginInfo.wYearMth = _rtn.mLoginInfo.wYearMth;
                LoginInfo.wCurrCodeAvailable = _rtn.mLoginInfo.wCurrCodeAvailable;
                LoginInfo.wChipCodeAvailable = _rtn.mLoginInfo.wChipCodeAvailable;
                LoginInfo.wPeriodCodeIn = _rtn.mLoginInfo.wPeriodCodeIn;
                LoginInfo.wCompLocationGrp = _rtn.mLoginInfo.wCompLocationGrp;
                LoginInfo.wPlaceDate = _rtn.mLoginInfo.wPlaceDate;
                LoginInfo.wPrinterRolling = _rtn.mLoginInfo.wPrinterRolling;
                LoginInfo.wPrinterChipB = _rtn.mLoginInfo.wPrinterChipB;
                LoginInfo.wPrinterChipI = _rtn.mLoginInfo.wPrinterChipI;
                LoginInfo.wPrinterExp = _rtn.mLoginInfo.wPrinterExp;
                LoginInfo.wPrinterIOU = _rtn.mLoginInfo.wPrinterIOU;
                LoginInfo.wPrinterReport = _rtn.mLoginInfo.wPrinterReport;
                LoginInfo.wPrintRow_Exp = _rtn.mLoginInfo.wPrintRow_Exp;
                LoginInfo.wPrintRow_Roll = _rtn.mLoginInfo.wPrintRow_Roll;
                LoginInfo.wDateStartTime = _rtn.mLoginInfo.wDateStartTime;
                LoginInfo.wDateEndTime = _rtn.mLoginInfo.wDateEndTime;
                LoginInfo.wExtLineGrp = _rtn.mLoginInfo.wExtLineGrp;
                LoginInfo.wNotForRolling = _rtn.mLoginInfo.wNotForRolling;
                LoginInfo.wRollVer = _rtn.mLoginInfo.wRollVer;
                LoginInfo.wTelbCompNoAvailable = _rtn.mLoginInfo.wTelbCompNoAvailable;
                LoginInfo.wDept = _rtn.mLoginInfo.wDept;
                LoginInfo.wDeptRid = _rtn.mLoginInfo.wDeptRid;
                LoginInfo.wTeamRid = _rtn.mLoginInfo.wTeamRid;
                LoginInfo.wTeamName = _rtn.mLoginInfo.wTeamName;
                LoginInfo.wIsOverseaLocation = _rtn.mLoginInfo.wIsOverseaLocation;
                LoginInfo.wCheckActionMode = _rtn.mLoginInfo.wCheckActionMode ?? '1';
                LoginInfo.UsrTelExt = _rtn.mLoginInfo.wTelExt;
                LoginInfo.wRoleCd = _rtn.mLoginInfo.wRoleCd;
                LoginInfo.wCompShortName = _rtn.mLoginInfo.wCompShortName;
                LoginInfo.wCompMainShortName = _rtn.mLoginInfo.wCompMainShortName;
                LoginInfo.wCageShortName = _rtn.mLoginInfo.wCageShortName;
                LoginInfo.wCageMainShortName = _rtn.mLoginInfo.wCageMainShortName;

                LoginInfo.wLastMthEndYearMth = _rtn.mLoginInfo.wLastMthEndYearMth;
                LoginInfo.wActionCode = _rtn.mLoginInfo.wActionCode;

                //AllowLogin = true;
            }

            //AllowLogin = true;
            if (isLogined) {
                Thread.CurrentThread.CurrentCulture = CultureInfo.CreateSpecificCulture(LoginInfo.wUsrSysLang);
                Thread.CurrentThread.CurrentUICulture = CultureInfo.CreateSpecificCulture(LoginInfo.wUsrSysLang);

                List<RollsMary.Share.Models.RoleFunctionModel> _convertList = new List<Share.Models.RoleFunctionModel>();

                if (isOffline) {

                    GetRoleFunctionList_OfflineRp _rp = __repository.GetRoleFunctionList_Offline(LoginInfo.wUserId);
                    _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RollsMary.Share.Models.RoleFunctionModel>()));

                } else {
                    GetRoleFunctionListRp _rp = __repository.GetRoleFunctionList(LoginInfo.wUserId);
                    _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RollsMary.Share.Models.RoleFunctionModel>()));

                }
                LoginInfo.RoleFunctionList = _convertList;
                LoginInfo.wIsDICJ = Check_RoleFunction("VIEW", "AGENT_SUMMARY_DICJ");

                // Save Setting file again becasue of isCounter
                WriteSettingXML();

                //GetCurrList();
                GetCurrList_All();
                GetChipList();
                GetLevelSet();//agentlst
                //GetManilaCompRollCombo();
                GetCRMDBLookup();
                GetDepartment();
                GetRollCombo(pCompNo);
                GetAllRollCombo();
                GetFunctionSort();
                GetTelSysysPrefixCode();
                GetRegionLst();
                GetPaymentMethodLst();
                GetInTouchIdentityLst();
                LoginInfo.wIsCounter = wIsCounter;
                if (LoginInfo.wIsCounter && string.IsNullOrEmpty(LoginInfo.wDevice) && SysInfo.GetLoginInfoSysParam("ON_TELB", "") != "Y") {//新SCM系統不需要顯示Monitor
                    Process.Start(AppDomain.CurrentDomain.BaseDirectory + "/RollsMary.Monitor.exe");
                    //sendMessage
                    Func.SendMoniterMessage(new DualMonDataModel() { wMsgType = "LoremCommon", wMsgInfo = LoginInfo.wGroupMessage });
                    Func.SendMoniterMessage(new DualMonDataModel() { wMsgType = "LoremCage", wMsgInfo = LoginInfo.wCompMessage });
                }
                IsBusy = false;
                MainWindow main = new MainWindow();
                Window win = Application.Current.MainWindow;
                App.Current.MainWindow = main;
                MainViewModel context = ViewModelLocator.Main;
                main.DataContext = context;
                main.Show();
                win.Close();
                SysInfo.IsCloseAndReLogin = false;
            }
        }

        private async void GetFunctionSort() {
            GetFunctionSortRp _rp = await __repository.GetFunctionSort(0);
            if (_rp.msg == "OK" && _rp.wLst != null)
                SysInfo.FunctionSortList = _rp.wLst.Select(s => s.CastWithPropertyNames<FunctionSortModel>()).ToList();
        }

        private void GetCompany_UserControl() {
            GetCompany_UserControlRp _u = __repository.GetCompany_UserControl();
            List<UcCompanyModel> _convertList = new List<UcCompanyModel>();
            if (_u.msg == "OK") {
                if (_u.wLst != null) {
                    _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<UcCompanyModel>()));
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
            }

            CompanyResult = _convertList;
            SysInfo.UcCompany = _convertList;
            if (!string.IsNullOrEmpty(__registryCageValue))
                wCageCodeIn = __registryCageValue;
            else
                wCageCodeIn = _convertList.Select(s => s.wCageCodeIn).FirstOrDefault();
            //RaisePropertyChanged("CompanyResult"));
        }

        private void GetServiceCounter() {
            try {
                GetServiceCounterRp _u = __repository.GetServiceCounter();
                if (_u.msg == "OK") {
                    if (_u.wLst != null) {
                        _ServiceCounter = _u.wLst.ToList();
                        BindServiceCounter = _ServiceCounter.Where(q => q.wRollexCompNo == wCompNo).ToList();
                        SysInfo.mServiceCounter = new List<mServiceCounterModel>();
                        _u.wLst.ToList().ForEach(e => SysInfo.mServiceCounter.Add(e.CastWithPropertyNames<Share.Models.mServiceCounterModel>()));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                }
            } catch { }
        }

        private void GetLookup() {
            GetLookUpRp _u = __repository.GetLookUp();

            List<Share.Models.mLookupModel> _convertList = new List<Share.Models.mLookupModel>();
            if (_u.msg == "OK") {
                if (_u.mLst != null)
                    _u.mLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.mLookupModel>()));
            } else {
                MessageBox.Show(Lang.global_msgFail + "\n" + _u.msg);
            }
            //過濾wUserLineGrp
            SysInfo.mLookup = _convertList;
            //過濾wUserLineGrp
            SysInfo.mLookupLineGrp = new List<mLookupModel>(_convertList);
        }

        private void GetCRMDBLookup() {
            try {
                GetCRMDBLookupRp _u = __repository.GetCRMDBLookUp(new GetCRMDBLookupRt() { pLang = LoginInfo.wUsrSysLang });
                List<mCRMLookupModel> _convertList = new List<mCRMLookupModel>();
                if (_u.msg == "OK") {
                    if (_u.wLst != null)
                        _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<mCRMLookupModel>()));
                } else {
                    MessageBox.Show(Lang.global_msgFail + "\n" + _u.msg);
                }

                SysInfo.mCRMDBLookup = _convertList;
            } catch { }
        }

        private void GetAccessCode() {
            if (SysInfo.mSysTable.Where(s => s.wItemCode == "ACCESS_CODE").Any())
                __enableRegisterCore = SysInfo.mSysTable.Where(s => s.wItemCode == "ACCESS_CODE").FirstOrDefault().wValue;
        }

        private void GetTelSysysPrefixCode() {
            if (SysInfo.mSysTable.Where(s => s.wItemCode == "CISCO_CLICK_TO_CALL_URL" && wCompNo == LoginInfo.wCompMainNo).Any()) {
                __telSysPrefixCode = SysInfo.mSysTable.Where(s => s.wItemCode == "CISCO_CLICK_TO_CALL_URL" && s.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wLocationGrp).FirstOrDefault() ?? "";
                __telSysPrefixCode = __telSysPrefixCode.Replace("[PREFIX]", "").Trim();
            }
            // assign one more time (Add __telSysPrefixCode to LoginInfo.wExt & LoginInfo.wTelExt)            
            CiscoTelExtIn = CiscoTelExtIn;
            CiscoTelExtOut = CiscoTelExtOut;
        }

        private async void GetDeviceIdentityMapping() {
            NetworkInterface[] nics = NetworkInterface.GetAllNetworkInterfaces();
            string _deviceID = string.Empty;
            foreach (NetworkInterface adapter in nics) {
                if (_deviceID == string.Empty) {
                    _deviceID = adapter.GetPhysicalAddress().ToString();
                }
            }

            if (string.IsNullOrEmpty(_deviceID))
                _deviceID = Environment.MachineName;

            GetDeviceIdentityMappingRp _rp = await __repository.GetDeviceIdentityMapping(new GetDeviceIdentityMappingRt() {
                pDeviceID = _deviceID
            });

            if (_rp != null && _rp.wLst != null) {
                CiscoTelExtIn = _rp.wLst.Where(w => w.wType == "CISCO").Select(s => s.wIdentity).FirstOrDefault() ?? "";
            } else {
                CiscoTelExtIn = "";
            }
        }

        private async void GetSysAvailableCurrencyList() {
            GetCurrencyRp _rp = await __repository.GetCurrency(new GetCurrencyRt() {
                pCurrCode = ""
            });

            List<CurrencyModel> _lst = new List<CurrencyModel>();

            if (_rp.wLst != null)
                _lst = _rp.wLst.Select(s => s.CastWithPropertyNames<CurrencyModel>()).ToList();

            SysInfo.SysAvailableCurrencyList = _lst;
        }

        private void GetCurrList() {
            GetCurrListRp _rp = __repository.GetCurrList(new GetCurrListRt() {
                pCurrCode = "",
                pLineGrp = "",
                pToCurrCode = "HKD",
                pYearMth = ""
            });

            List<CurrencyModel> _lst = new List<CurrencyModel>();

            if (_rp.wLst != null)
                _rp.wLst.ToList().ForEach(e => _lst.Add(e.CastWithPropertyNames<CurrencyModel>()));

            SysInfo.CurrencyList = _lst;
        }

        private void GetCurrList_All() {
            GetCurrListToCurrRp _rp = __repository.GetCurrListToCurr(new GetCurrListRt() {
                pCurrCode = "",
                pLineGrp = "",
                pToCurrCode = "",
                pYearMth = ""
            });

            List<CurrencyModel> _lst = new List<CurrencyModel>();

            if (_rp.wLst != null)
                _rp.wLst.ToList().ForEach(e => _lst.Add(e.CastWithPropertyNames<CurrencyModel>()));

            SysInfo.CurrencyList_All = _lst;
        }

        private async void GetChipList() {
            GetChipListRp _rp = await __repository.GetChipList(new GetChipListRt() {
                pCompNo = 0,
                bPageSize = 999,
                bPageNum = 1
            });

            List<Share.Models.ChipModel> _lst = new List<Share.Models.ChipModel>();
            List<Share.Models.ChipModel> _lstAll = new List<Share.Models.ChipModel>();

            if (_rp != null && _rp.wLst != null) {
                _rp.wLst.Where(q => q.wCompNo == LoginInfo.wCompNo).ToList().ForEach(e => _lst.Add(e.CastWithPropertyNames<Share.Models.ChipModel>()));
                _rp.wLst.ToList().ForEach(e => _lstAll.Add(e.CastWithPropertyNames<Share.Models.ChipModel>()));
            }

            SysInfo.ChipList = _lst;
            SysInfo.ChipListAll = _lstAll;
        }

        private async void GetCountry() {
            GetCountryListRp _u = await __repository.GetCountryList();

            List<Share.Models.vwCountryModel> _convertList = new List<Share.Models.vwCountryModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<Share.Models.vwCountryModel>()));

            SysInfo.vwCountry = _convertList;
        }

        private void GetSysTable() {
            GetSysTableRp _u = __repository.GetSysTable();

            List<Share.Models.mSysTableModel> _converList = new List<Share.Models.mSysTableModel>();
            foreach (var item in _converList) {
                if (item.wItemCode == "MANILA_COMP") {
                    LoginInfo.wManilaCompNo = item.wValue;
                }
                if (item.wItemCode == "ALLSELECT_ROLLMODE_COMP") {
                    LoginInfo.wAllSelectRollModeCompNo = item.wValue;
                }
            }
            if (_u.mSysTableLst != null)
                _u.mSysTableLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.mSysTableModel>()));

            SysInfo.mSysTable = _converList;
            GetAccessCode();
        }

        private void GetAddressList() {
            GetAddressListRp _rp = new GetAddressListRp();
            _rp = __repository.GetAddressList(new GetAddressListRt() {
                pLevel = 4,
                pCountryCode = string.Empty,
                pRefCode = string.Empty
            });

            List<Share.Models.mCountryDtlModel> _converList = new List<Share.Models.mCountryDtlModel>();
            if (_rp.wLst != null)
                _rp.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.mCountryDtlModel>()));

            SysInfo.CountryDtlModel = _converList;
        }


        private async void GetDepartment() {
            GetDepartmentRp _u = await __repository.GetDepartment();

            List<Share.Models.DepartmentModel> _converList = new List<DepartmentModel>();
            if (_u.mDepartmentLst != null)
                _u.mDepartmentLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.DepartmentModel>()));
            SysInfo.Department = _converList;
        }

        private async void GetLevelSet() {
            GetLevelSetLstRp _u = await __repository.GetLevelSet(new GetLevelSetLstRt() { wAgentLevel = null });

            List<Share.Models.mLevelSetModel> _converList = new List<Share.Models.mLevelSetModel>();

            if (_u.mLst != null)
                _u.mLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.mLevelSetModel>()));

            SysInfo.mLevelSet = _converList;
        }

        private async void GetCreditDaySet() {
            GetCreditDaySetRp _u = await __repository.GetCreditDaySetAsync();

            List<mCreditDaySetModel> _converList = new List<mCreditDaySetModel>();
            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mCreditDaySetModel>()));
            SysInfo.CreditDaySetModelLst = _converList;
        }

        private async void GetManilaCompRollCombo() {
            GetManilaCompRollComboRp _u = await __repository.GetManilaCompRollCombo(new GetManilaCompRollComboRt() { pCompNo = 0 });

            List<Share.Models.ManilaCompRollComboModel> _converList = new List<Share.Models.ManilaCompRollComboModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<Share.Models.ManilaCompRollComboModel>()));

            SysInfo.ManilaCompRollCombo = _converList;
        }

        private async void GetRollCombo(int pCompNo) {
            GetRollComboRp _u = await __repository.GetRollCombo(new GetRollComboRt() { pCompNo = pCompNo });

            List<RollComboModel> _converList = new List<RollComboModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<RollComboModel>()));

            SysInfo.RollCombo = _converList;
        }

        private async void GetAllRollCombo() {
            GetALLRollComboRp _u = await __repository.GetALLRollCombo();

            List<mRollComboModel> _converList = new List<mRollComboModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mRollComboModel>()));

            SysInfo.RollComboAll = _converList;
        }

        private async void GetRegionLst() {
            GetmLookUpCRMListRp _u = await __repository.GetmLookUpCRMListAsync(new GetmLookUpListRt() { pType = "REGION", pLang = "zh-tw" });

            List<RegionModel> _converList = new List<RegionModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<RegionModel>()));

            SysInfo.RegionList = _converList;
        }

        private async void GetPaymentMethodLst() {
            GetmLookUpListRp _u = await __repository.GetmLookUpListAsync(new GetmLookUpListRt() { pType = "VIP_PAYMETHOD", pUserLineGrp = null });

            List<PaymentMethodModel> _converList = new List<PaymentMethodModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<PaymentMethodModel>()));

            SysInfo.PaymentMethodList = _converList;
        }

        private async void GetInTouchIdentityLst() {
            GetmLookUpListRp _u = await __repository.GetmLookUpListAsync(new GetmLookUpListRt() { pType = "ACCT_AUTHTYPE", pUserLineGrp = null });

            List<mLookupModel> _converList = new List<mLookupModel>();

            if (_u.wLst != null)
                _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mLookupModel>()));

            SysInfo.InTouchIdentityList = _converList;
        }

        private void GetSMSDisplayTypeList() {
            GetSMSDisplayTypeListRp _rp = __repository.GetSMSDisplayTypeList();

            if (_rp?.wLst != null)
                _rp.wLst.ToList().ForEach(e => SMSTypeLst.Options.Add(new Option() { Key = e.DisplayType, Title = e.Title }));
        }

        public void CheckUpdateApplicationUpdate() {
            if (string.IsNullOrEmpty(__updateClientFolder))
                __updateClientFolder = "StartUpRollsClient";
            ApplicationUpdateChecker.CheckUpdate(__updateClientFolder, false, wLoctionGrp);
        }

        public void CheckUpdateMary() {
            ApplicationUpdateChecker.CheckUpdate("", true, wLoctionGrp);
        }

        public void ProcessStartUp() {
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            IsBusy = true;
            try {
                Process[] foundProcesses = Process.GetProcessesByName("StartUpRollsClient");
                //if (foundProcesses.Count() < 1) {
                if (Environment.GetCommandLineArgs().Length == 1) {
                    //MessageBox.Show(Environment.GetCommandLineArgs()[0].ToString());
                    CheckUpdateApplicationUpdate();
                    if (__autoUpdateOn) {
                        CheckUpdateMary();
                    }
                } else {
                    //MessageBox.Show(Environment.GetCommandLineArgs()[1].ToString());
                    foreach (Process p in foundProcesses) {
                        p.Kill();
                        p.WaitForExit();
                    }
                    CheckUpdateApplicationUpdate();
                }
            } catch (Exception e) {
                _Log.Fatal("Exception: " + e.Message);
            }
            IsBusy = false;
        }

        private void WriteSettingXML() {
            WPFClientSetting _setting = Utils.GetClientSetting(SysInfo.STR_ENDPOINT);
            _setting.CageCodeIn = wCageCodeIn;
            _setting.MainCurrCode = wCurrCode;
            _setting.IsCounter = wIsCounter ? "Y" : "N";
            _setting.CRMCounterRid = wServiceCounterRid;
            _setting.wDevice = wDevice;

            //Reg Ext
            if (string.IsNullOrEmpty(CiscoTelExtOut))
                _setting.TelExtNo = "0";
            else {
                if (BaseIsTelB) {
                    _setting.TelExtNo = CiscoTelExtOut;
                } else {
                    _setting.TelExtNo = int.Parse(CiscoTelExtOut).ToString();
                }

            }


            Utils.SetClientSetting(_setting);

            //write config xml file
            Utils.SetClientSetting(_setting);
        }
    }
}