using ApplicationInstance.Messaging;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Ioc;
using GalaSoft.MvvmLight.Messaging;
using Gma.System.MouseKeyHook;
using Microsoft.Practices.ServiceLocation;
using Microsoft.Win32;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.View;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Core.CoreService;
using RollsMary.Core.Model;
using RollsMary.Core.View;
using RollsMary.Core.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Deployment.Application;
using System.IO;
using System.Linq;
using System.Management;
using System.Reflection;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Threading;
using static RollsMary.Share.Global.Constants.AgentApplication;
using static RollsMary.Share.Global.Constants.Department;

namespace RollsMary.Core.ViewModel {

    public class MainViewModel : ViewModelBase {

        #region private properties

        private BaseCore __currentView = null;

        private IKeyboardMouseEvents __inputDeviceEvents;
        private static DateTime __QRCodeStartInputTime = DateTime.Now;
        //private List<System.Windows.Forms.Keys> __startKeysPattern = new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.LShiftKey, System.Windows.Forms.Keys.F11 };
        //private List<System.Windows.Forms.Keys> __endKeysPattern = new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.LShiftKey, System.Windows.Forms.Keys.F11 };

        //private List<System.Windows.Forms.Keys> __inputKeyList = new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0 , System.Windows.Forms.Keys.D0 , System.Windows.Forms.Keys.D0 };
        private string __inputKeyStr = "";

        private BaseCore __agentSummarySearchControl = null;
        private BaseCore __agentSummaryLightControl = null;

        private AgentNavigateHistoryViewModel __agentNavigateHistoryViewModel = null;
        private NavigateHistoryViewModel __navigateHistoryViewModel = null;
        private NavigationBarViewModel __navigationBarViewModel = null;
        private SearchDepositViewModel __searchDepositVM = null;
        private SearchMarkerViewModel __searchMarkerVM = null;
        private SearchCRMBookingViewModel __searchCRMBookingVM = null;
        private DispatcherTimer __timer;
        private DispatcherTimer __telbTimer;
        private DispatcherTimer __cashTransferRefundTimer;
        private DispatcherTimer __agentApplicationTimer;
        private DispatcherTimer __pitTimer;
        private DispatcherTimer __CFAPPTimer;
        private DispatcherTimer __IRAPPTimer;
        private DispatcherTimer __exchangeTimer;
        private bool __cardReaderInited = false;
        private volatile bool __isQRDataNamedPipeServerStreamStarted = false;
        //FileSystemWatcher __watcher = null;
        private IXDListener __listener;
        private IXDBroadcast __broadcast;
        private bool __isQREnabled = false;
        private string __DB_Connect = "";

        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        private Service.ICoreRepository __repository;
        private readonly ISignalRHubService __signalRHubService;

        private long qrCodeUpdateUserRid = 0;
        private string qrCodeRequestFnCode = "";
        private string requestType = "NORMAL";

        #endregion private properties

        //Constructor
        public MainViewModel(Service.ICoreRepository pICoreRepository, ISignalRHubService pSignalRHubService) {
            if (App.GetWebConfigValue("IsDowntimeMode") == "Y") {
                __DB_Connect = "LiveDowntime";
                SysInfo.IsDownTimeMode = true;
            }
            else {
                __DB_Connect = SysInfo.mSysTable.Where(q => q.wItemCode == "DB_CONNECT").Select(s => s.wValue).FirstOrDefault();
                SysInfo.IsDownTimeMode = false;
            }

            __repository = pICoreRepository;
            __signalRHubService = pSignalRHubService;
            RegisterMessages();
            SetCommand_Enable();

            __timer = new DispatcherTimer();
            __timer.Interval = TimeSpan.FromSeconds(10);
            __timer.Tick += timer_Tick;
            __timer.Start();

            __cashTransferRefundTimer = new DispatcherTimer();
            __cashTransferRefundTimer.Tick += CashTransferRefundTimer_Tick;
            __cashTransferRefundTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __cashTransferRefundTimer.Start();

            __agentApplicationTimer = new DispatcherTimer();
            __agentApplicationTimer.Tick += AgentApplicationTimer_Tick;
            __agentApplicationTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __agentApplicationTimer.Start();

            __pitTimer = new DispatcherTimer();
            __pitTimer.Tick += PitTimer_Tick;
            __pitTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __pitTimer.Start();

            __CFAPPTimer = new DispatcherTimer();
            __CFAPPTimer.Tick += CFAPPTimer_Tick;
            __CFAPPTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __CFAPPTimer.Start();

            __IRAPPTimer = new DispatcherTimer();
            __IRAPPTimer.Tick += IRAPPTimer_Tick;
            __IRAPPTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __IRAPPTimer.Start();

            __exchangeTimer = new DispatcherTimer();
            __exchangeTimer.Tick += ExchangeTimer_Tick;
            __exchangeTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __exchangeTimer.Start();

            __telbTimer = new DispatcherTimer();
            __telbTimer.Tick += TelbTimer_Tick;
            __telbTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __telbTimer.Start();

            SetDefaultStaffCardCommand = new RelayCommand(InitCardReaderSettings);
            ShiftCutCommand = new RelayCommand(OnShiftCutCommand);
            AgentSummaryLightClickCommand = new RelayCommand(OnAgentSummaryLightClickCommand);
            NavHistoryClickCommand = new RelayCommand(OnNavHistoryClickCommand);
            AddNewIOUCommand = new RelayCommand(OnAddNewIOUCommand);
            Call_FinancialCentreCommand = new RelayCommand(Call_FinancialCentre);
            ClearAgentFromCardReader = new RelayCommand(OnClearAgentFromCardReader);
            RedirectCounterRolling = new RelayCommand(OnRedirectCounterRolling);


            QR_AddNewIOUCommand = new RelayCommand(QR_OnAddNewIOUCommand);
            QR_Call_FinancialCentreCommand = new RelayCommand(QR_Call_FinancialCentre);
            QR_Call_RollingCentreCommand = new RelayCommand(QR_Call_RollingCentre);
            QR_Call_SettlementCommand = new RelayCommand(QR_Call_Settlement);

            ShowIVRCommand = new RelayCommand(OnShowIVRCommand);

            //string _isEnableF1 = "FALSE";
            //_isEnableF1 = (GetWebConfigValue("IsEnableF1") ?? "").ToUpper();
            //if (_isEnableF1 == "TRUE" || _isEnableF1 == "A" || _isEnableF1 == "1") {
            ShowDevCommand = new RelayCommand(OnShowDevCommand);
            //}
            StartTrace = new RelayCommand(OnStartTrace);
            EndTrace = new RelayCommand(OnEndTrace);


            AddControlsView();
            CreateControlsViewModelInstance();

            //Load for Static
            CoreSysInfoService _CoreSysInfoService = new CoreSysInfoService();
            _CoreSysInfoService.GetLookup();
            _CoreSysInfoService.GetLookUpLineGrp();
            _CoreSysInfoService.GetCompShift_ByCompNo();
            _CoreSysInfoService.GetCompany_UserControl();
            _CoreSysInfoService.GetLevelSet_UserControl();
            _CoreSysInfoService.GetCountry();
            _CoreSysInfoService.GetCountryCode();
            _CoreSysInfoService.GetRoleList_ByCompNo();
            _CoreSysInfoService.GetTranLogTable();
            _CoreSysInfoService.GetSysTableType();
            //_CoreSysInfoService.GetLineGrpUsr();
            //Start SignalR connection after init data ready
            __signalRHubService.UnRegisterListener();
            __signalRHubService.RegisterListener();

            ShowApproval = false;
            ShowTelbDet = false;
            ShowSCMv3Telebet = false;
            ShowBtnTelbV2 = false;
            ShowPokerTranCentre = false;
            ShowHoldChipTran = false;
            wUserId = LoginInfo.wUserId;

            if (SysInfo.IsTouchDevice) {
                OnFunctionMessage(new FunctionMessage {
                    pLibraryName = "RollsMary.Place.dll",
                    pNamespace = "RollsMary.Place.View.PlaceFloorPlanView",
                    pRtnToken = null,
                    pParam = null,
                    pAuthorized = null,
                    pParentTypeKey = null,
                    pCallMethod = CallMethod.Page,
                    pActionType = ActionType.NONE,
                    pMenuFunctionCd = ViewModelCode.PLACE_FLOOR_PLAN
                });

                ResizeMode = ResizeMode.NoResize;
                WindowState = WindowState.Maximized;
            }
            else {
                if (LoginInfo.wLineGrp == "") {
                    ShowTelbDet = true;
                    ShowSCMv3Telebet = true;
                    ShowBtnTelbV2 = true;
                }
                if (!SysInfo.isTelbComp()) {
                    ShowTelbDet = false;
                    ShowSCMv3Telebet = false;
                    ShowBtnTelbV2 = false;
                }
                ShowPokerTranCentre = IsPokerComp();
                ShowHoldChipTran = IsHoldChipTranComp();

                //檢查Monitor裡面的照片,如果名字不存在就刪除
                if (LoginInfo.wIsCounter) {
                    GetMonitorPhoto();
                    StartCageCardRead();
                }
                GetCashTransferRefundCount();
                GetUnCompletedApprovedAgentApplicationCount();
                GetPitRequestCount();
                GetCFAPPRequestCount();
                GetIRAPPRequestCount();
                GetRemittanceTranExchangeCount();
                GetCustomerCountTelebetTran();
                GetTelebetTranFundInRequestCount();
                GetTelebetTranListCount();
                GetTelebetV2TranCount();
                GetCustExtRollRequestCount();
                GetCreditControlMessage();
                GetDeptNotificationCount();
                GetDeviceList();
                GetPokerTranCentreCount();
                GetCRMReqBookingQty();
                GetHoldChipTranCount();

                //Attach Global Property
                Variable.StaticPropertyChanged += Variable_GlobalPropertyChanged;

                if (LoginInfo.wCheckActionMode != '1')
                    ForceInitCardReaderSettings();

                //OP#6129
                OnFunctionMessage(new FunctionMessage {
                    pLibraryName = "RollsMary.Agent.dll",
                    pNamespace = "RollsMary.Agent.View.AgentRecentRemarkHisView",
                    pRtnToken = null,
                    pParam = null,
                    pAuthorized = null,
                    pParentTypeKey = null,
                    pCallMethod = CallMethod.Page,
                    pActionType = ActionType.NONE,
                    pMenuFunctionCd = ViewModelCode.AGENTRECENTREMARKHIS
                });

                SetDICJ();
            }

            string _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(_allowQRScan)) {
                _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }

            __isQREnabled = LoginInfo.wIsCounter && _allowQRScan == "Y";
            if (__isQREnabled) {
                UnsubscribeInputHook();
                SubscribeInputHook(Hook.GlobalEvents());

                InitApplicationInstanceMessage(XDTransportMode.WindowsMessaging);

                __listener.RegisterChannel("RollsMaryQR");
                __listener.RegisterChannel("RollsMaryQR_APPS");

                //string _qrFilePath = AppDomain.CurrentDomain.BaseDirectory + "QRAgent.txt";

                //One file approach
                //File.WriteAllText(_qrFilePath, "");

                //__watcher = new FileSystemWatcher(AppDomain.CurrentDomain.BaseDirectory);
                //__watcher.Path = AppDomain.CurrentDomain.BaseDirectory;
                //__watcher.Filter = "QRAgent.txt";
                //__watcher.EnableRaisingEvents = true;
                //__watcher.NotifyFilter = NotifyFilters.LastWrite | NotifyFilters.Size;
                //__watcher.Changed += new FileSystemEventHandler(watcher_Changed);                

                //StartListenQRNamedPipeServerStream();
            }
            //var xmpp = XMPPChatService.GetSingleton();
            ////xmpp.NewGroupChatMessage += Xmpp_NewGroupChatMessage;
            ////xmpp.NewInvitation += Xmpp_NewInvitation;
            ////xmpp.NewMessage += Xmpp_NewMessage;
            ////xmpp.OnAuthError += Xmpp_OnAuthError;
            ////xmpp.CreateRoom("", "test1_nickname");
            ////xmpp.Invite("testxmpp");

            //Task.Run(() => {
            //    if (!xmpp.IsAuth) {
            //        ShowMessage(DialogType.Error, "IM Service Auth failure");
            //    }
            //});

            if (!GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.IsRegistered<PopupBlackLstViewModel>()) {
                GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Register<PopupBlackLstViewModel>();
                Microsoft.Practices.ServiceLocation.ServiceLocator.Current.GetInstance<PopupBlackLstViewModel>();
            }
        }

        //private void Xmpp_NewMessage(User arg1, string arg2) {
        //    //CreatePopup(typeof(ProfileView),
        //    //    "",
        //    //    new ModelBase() { bFunctionCd = ViewModelCode.PROFILE },
        //    //    true,
        //    //    ActionType.EDIT,
        //    //    true
        //    //    );
        //}
        //private WeChatWindow wechat;
        //private void Xmpp_NewInvitation(string subject) {
        //    if (wechat == null) {
        //        wechat = new WeChatWindow();

        //        wechat.Closed += (sender, e) => {
        //            var _xmpp = XMPPChatService.GetSingleton();
        //            _xmpp.ExitRoom();
        //            wechat = null;
        //        };
        //        var dept_crm = SysInfo.Department
        //            .Where(x => (x.wUserLineGrp ?? string.Empty) == LoginInfo.wLineGrp && x.wIsRealDept == 'Y' && x.wCode?.ToUpper() == LoginInfo.wDept?.ToUpper())
        //            .Select(x => x.wDeptCode_CRM).FirstOrDefault();
        //        Messenger.Default.Send<string>(subject, "WeChat_Title");
        //        var xmpp = XMPPChatService.GetSingleton();
        //        xmpp.EnterRoom((String.IsNullOrWhiteSpace(dept_crm) ? LoginInfo.wDept?.ToUpper() : dept_crm) + "_" + LoginInfo.wUserId + "_" + LoginInfo.wCName);
        //        wechat.Show();
        //    }
        //}

        //private void Xmpp_NewGroupChatMessage(User user, string message) {
        //    //throw new NotImplementedException();
        //}

        private List<DynamicUC> __agentsummarypool = new List<DynamicUC>();

        /// This property is used to hold the all dll loaded into the memory to avoid duplicate loading of same dll.
        /// </summary>
        private static List<DynamicType> __dynamicTypeList = new List<DynamicType>();
        public static List<DynamicType> DynamicTypeList {
            get { return __dynamicTypeList; }
            set { __dynamicTypeList = value; }
        }

        private static List<DynamicType> __dynamicTypeList_Popup = new List<DynamicType>();
        public static List<DynamicType> DynamicTypeList_Popup {
            get { return __dynamicTypeList_Popup; }
            set { __dynamicTypeList_Popup = value; }
        }

        private ResizeMode __resizeMode = ResizeMode.CanResize;

        public ResizeMode ResizeMode {
            get { return __resizeMode; }
            set { Set(() => ResizeMode, ref __resizeMode, value); }
        }

        private WindowState __windowState = WindowState.Maximized;

        public WindowState WindowState {
            get { return __windowState; }
            set { Set(() => WindowState, ref __windowState, value); }
        }

        private string __display = "";

        public string Display {
            get { return __display; }
            set { Set(() => Display, ref __display, value); }
        }

        //private void watcher_Changed(object sender, FileSystemEventArgs e) {
        //    string _qrFilePath = AppDomain.CurrentDomain.BaseDirectory + "QRAgent.txt";
        //    string _agentStr = File.ReadAllText(_qrFilePath);

        //    if (!string.IsNullOrEmpty(_agentStr)) {
        //        try {
        //            string[] _strArr = _agentStr.Split('|');

        //            if (_strArr.Length == 3) {
        //                string _agentCode = _strArr[0] + _strArr[1];
        //                string _agentName = _strArr[2];

        //                if (!string.IsNullOrEmpty(_agentCode)) {
        //                    if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.wAgentCode != _agentCode || UcAgentCdVMCardReader.wAgentCName != _agentName)
        //                        UpdateAgentDataFromInputDevice(_agentCode, _agentName);
        //                }
        //            }
        //        } catch (Exception _ex) {
        //            MessageBox.Show(_ex.Message);
        //        }
        //    }
        //}
        private bool IsPokerComp() {
            if (SysInfo.PokerCompanyLst == null) {
                GetPokerCompanyLstRp _u = __repository.GetPokerCompanyLst();
                List<mPokerCompanyModel> _converList = new List<mPokerCompanyModel>();
                if (_u.wLst != null)
                    _u.wLst.ToList().ForEach(e => _converList.Add(e.CastWithPropertyNames<mPokerCompanyModel>()));

                SysInfo.PokerCompanyLst = _converList;
            }
            if (SysInfo.PokerCompanyLst.Where(w => w.wCompNo == LoginInfo.wCompNo).Any())
                return true;

            return false;
        }

        private bool IsHoldChipTranComp() {
            return false; //先不顯示
        }

        private bool QrCodePopUpOnOff = true;
        private void OnMessageReceived(object sender, XDMessageEventArgs e) {
            if (e == null || e.DataGram.Message == null)
                return;

            string _agentStr = e.DataGram.Message;

            if (e.DataGram.Channel == "RollsMaryQR_APPS") {

                if (QrCodePopUpOnOff) {
                    try {

                        QrCodePopUpOnOff = false;

                        Share.Models.SUNAppQRCodeModel _res = JsonConvert.DeserializeObject<Share.Models.SUNAppQRCodeModel>(_agentStr);
                        Share.Models.SUNAppQRCodeDtlModel _resDtl = _res.services.First();
                        for (int i = 0; i < _res.services.Count(); i++) {
                            _res.services[i].seqNo = (i + 1);
                        }

                        SetQRCodeInfoRt _rt = new SetQRCodeInfoRt() { pAgentCName = _resDtl.agentName, pAgentCode = _resDtl.agentCode, pQRCodeStr = _agentStr };
                        SetQRCodeInfoRp _u = __repository.SetQRCodeInfo(_rt);
                        SetQRCodeRp _rp = new SetQRCodeRp();

                        if (_u.wLst != null) {
                            _resDtl.agentSysName = _u.wLst.First().wCName;

                            if (_u.msg == "OK") {

                                if (ShowDialogMessage_QRCodeV2(_res, _u.msg, "", DialogType.Information)) {

                                    _rp = SetPitRequestActionQRCode(_res.services, _u.wLst.First());
                                    if (_rp.msg == "OK") {
                                        OnPitCommand();
                                    }
                                    else {
                                        ShowMessage(DialogType.Error, _rp.msg);
                                    }

                                    //ShowCardReaderBtn = false;
                                    //ShowQRCodeBtn = true;
                                    //SunAppsQRCodeVlaue = _res;
                                    //ShowQRCodeBtnValue = _res.serviceType.ToString();
                                    //QRCodeRemark = string.Concat(Lang.txtOperator, " : ", _res.authorName, " ", Lang.global_txtTypeCode, " : ", _res.serviceTypeName, " ", Lang.Amount, " : ", (_res.amount ?? 0).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT), Lang.tenk, _res.currencyCode, " ", Lang.Remark, " : ", _res.remarks);
                                    //UpdateAgentDataFromInputDevice(_res.agentCode, _res.agentName, false);
                                }

                            }
                            else if (_u.msg != "OK" && string.IsNullOrEmpty(_u.wLst.First().wAgentCodeIn)) {

                                ShowDialogMessage_QRCodeV2(_res, _u.msg, "MISSING_AGENT", DialogType.Information);

                            }
                            else {

                                if (ShowDialogMessage_QRCodeV2(_res, _u.msg, "WRONG_CNAME", DialogType.Information)) {

                                    _resDtl.agentName = _resDtl.agentSysName;

                                    _rp = SetPitRequestActionQRCode(_res.services, _u.wLst.First());
                                    if (_rp.msg == "OK") {
                                        OnPitCommand();
                                    }
                                    else {
                                        ShowMessage(DialogType.Error, _rp.msg);
                                    }

                                    //ShowCardReaderBtn = false;
                                    //ShowQRCodeBtn = true;
                                    //SunAppsQRCodeVlaue = _res;
                                    //ShowQRCodeBtnValue = _res.serviceType.ToString();
                                    //QRCodeRemark = string.Concat(Lang.txtOperator, " : ", _res.authorName, " ", Lang.global_txtTypeCode, " : ", _res.serviceTypeName, " ", Lang.Amount, " : ", (_res.amount ?? 0).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT), Lang.tenk, _res.currencyCode, " ", Lang.Remark, " : ", _res.remarks);
                                    //UpdateAgentDataFromInputDevice(_res.agentCode, _res.agentName, false);

                                }

                            }

                        }
                        else {
                            ShowDialogMessage_QRCodeV2(_res, "此戶口不存在", "MISSING_AGENT", DialogType.Information);
                        }
                    }
                    catch (Exception _ex) {
                        qrCodeUpdateUserRid = 0;
                        MessageBox.Show(_ex.Message);
                    }
                    finally {
                        QrCodePopUpOnOff = true;
                    }
                }

            }
            else {

                ShowCardReaderBtn = true;
                ShowQRCodeBtn = false;
                ShowQRCodeBtnValue = null;

                if (!string.IsNullOrEmpty(_agentStr)) {
                    try {
                        string[] _strArr = _agentStr.Split('|');

                        if (_strArr.Length >= 3) {
                            string _agentCode = _strArr[0] + _strArr[1];
                            string _agentName = _strArr[2];

                            if (!string.IsNullOrEmpty(_agentCode)) {
                                if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.wAgentCode != _agentCode || UcAgentCdVMCardReader.wAgentCName != _agentName)
                                    UpdateAgentDataFromInputDevice(_agentCode, _agentName);
                            }
                        }
                    }
                    catch (Exception _ex) {
                        MessageBox.Show(_ex.Message);
                    }
                }
            }


        }

        private SetQRCodeRp SetPitRequestActionQRCode(SUNAppQRCodeDtlModel[] pServices, SetQRCodeInfoResult pAgent) {
            SetQRCodeRp _rp = new SetQRCodeRp();
            SetQRCodeRt _rt = new SetQRCodeRt();
            SUNAppQRCodeDataModel _data = new SUNAppQRCodeDataModel();
            List<SUNAppQRCodeDataModel> _reqList = new List<SUNAppQRCodeDataModel>();

            foreach (SUNAppQRCodeDtlModel _qd in pServices) {
                _data = new SUNAppQRCodeDataModel();

                _data.Seq = _qd.seqNo;
                _data.AgentCodeIn = pAgent.wAgentCodeIn;
                _data.CompNo = LoginInfo.wCompNo;
                _data.CageCodeIn = LoginInfo.wCageCodeIn;
                _data.CustName = _qd.authorName;
                _data.CurrCode = _qd.currencyCode ?? "";
                _data.Amount = _qd.amount ?? 0;
                _data.AppointmentCode = _qd.serviceNo;
                _data.UpdBy = qrCodeUpdateUserRid;
                _data.ShowType = "";
                _data.RollType = "";

                switch (_qd.serviceType) {
                    case 1:
                        //return Lang.global_fnNewMarker;
                        _data.TranType = "CHECKIN";
                        _data.ShowType = "A";
                        _data.RollType = "IOU";
                        requestType = "START";
                        break;
                    case 2:
                        _data.TranType = "DEPOSIT";
                        requestType = "NORMAL";
                        break;
                    case 3:
                        _data.TranType = "WITHDRAWAL";
                        requestType = "NORMAL";
                        break;
                    case 4:
                        //return Lang.txtSMSSCMv3BuyChip;
                        _data.TranType = "CHECKIN";
                        _data.ShowType = "A";
                        _data.RollType = "CHIPB";
                        requestType = "START";
                        break;
                    case 5:
                        _data.TranType = "ADDCAPITAL";
                        requestType = "START";
                        break;
                    case 6:
                        _data.TranType = "PAYCOMM";
                        requestType = "NORMAL";
                        break;
                    default:
                        _data.TranType = "";
                        requestType = "";
                        break;
                }

                _reqList.Add(_data);
            }
            qrCodeUpdateUserRid = 0;

            _rt.pRequestList = _reqList.ToArray();
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rp = __repository.SetPitRequestAction_QRCode(_rt);
            qrCodeRequestFnCode = "PITQRCODE";
            return _rp;
        }

        private void SubscribeInputHook(IKeyboardMouseEvents pEvents) {
            __inputDeviceEvents = pEvents;
            __inputDeviceEvents.KeyDown += OnKeyDown;
            __inputDeviceEvents.KeyUp += OnKeyUp;
            __inputDeviceEvents.KeyPress += HookManager_KeyPress;
        }

        private void UnsubscribeInputHook() {
            if (__inputDeviceEvents == null) return;
            __inputDeviceEvents.KeyDown -= OnKeyDown;
            __inputDeviceEvents.KeyUp -= OnKeyUp;
            __inputDeviceEvents.KeyPress -= HookManager_KeyPress;

            __inputDeviceEvents.Dispose();
            __inputDeviceEvents = null;
        }

        private void OnKeyDown(object sender, System.Windows.Forms.KeyEventArgs e) {
            //try {
            //    if (e == null)
            //        return;

            //    if (e.KeyCode == System.Windows.Forms.Keys.Oemtilde) {
            //        __inputKeyStr += "`";
            //        e.Handled = true;//Func.GetCharFromFormsKeyEvent(e));
            //    } else if (e.KeyCode == System.Windows.Forms.Keys.A) {
            //        if (__inputKeyStr.Length >= 2) {
            //            if (__inputKeyStr.Substring(__inputKeyStr.Length - 2, 2) == "``") {
            //                __inputKeyStr += "a";
            //                e.Handled = true;
            //            }
            //        }
            //    } else if (__inputKeyStr.Contains("``a")) {
            //        //e.Handled = true;
            //    }

            //    //string _QRData = string.Join("", __inputKeyStr.Select(s => s == System.Windows.Forms.Keys.Oemtilde ? '`' : Func.GetCharFromFormsKeyEvent(s)).ToString()));                
            //} catch (Exception _ex) {
            //    MessageBox.Show(_ex.Message);
            //}

            //----------------------------
            try {
                if (e == null)
                    return;

                string _orgInputKeyStr = __inputKeyStr;
                System.Diagnostics.Debug.WriteLine("--------" + e.KeyCode);

                char _currentChar = ' ';

                //if (!e.Shift && _keyValue >= (int)System.Windows.Forms.Keys.A && _keyValue <= (int)System.Windows.Forms.Keys.Z)
                //    _currentChar = (char)(_keyValue + 32);
                if (e.KeyCode == System.Windows.Forms.Keys.Oemplus) {
                    _currentChar = '+';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.OemMinus) {
                    _currentChar = '-';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.Oem3) {
                    if (__inputKeyStr.Length > 2 && __inputKeyStr.Substring(__inputKeyStr.Length - 1, 1) == "*" && __inputKeyStr.Substring(__inputKeyStr.Length - 3, 1) != "^") {
                        _currentChar = '~';
                    }
                    else {
                        _currentChar = '`';
                    }
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.OemQuestion) {
                    _currentChar = '/';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.OemSemicolon) {
                    _currentChar = '='; //Replace semicolon to "="
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.A) {
                    _currentChar = 'a';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.Z) {
                    _currentChar = 'z';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.Y) {
                    _currentChar = 'y';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.NumPad0) {
                    _currentChar = '0';
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.LShiftKey) {
                    //Do nothing
                }
                else if (e.KeyCode == System.Windows.Forms.Keys.Capital) {
                    //Do nothing

                }
                else
                    _currentChar = (char)e.KeyCode;

                __inputKeyStr += _currentChar.ToString();
                __inputKeyStr = __inputKeyStr.Replace("*", "");
                __inputKeyStr = __inputKeyStr.Replace("^ *", "");

                System.Diagnostics.Debug.WriteLine(">>>>" + __inputKeyStr);

                string _prefix = __inputKeyStr.Contains("~`a") ? "~`a" : "``a";

                if ((e.KeyCode == System.Windows.Forms.Keys.Oem3 && _currentChar != '~') || __inputKeyStr.Contains(_prefix)) {
                    e.Handled = true;
                }

                bool _isStart = __inputKeyStr.Contains(_prefix);//!(__startKeysPayttern.Except(__inputKeyList).Any());
                bool _isEnd = __inputKeyStr.Contains("``z");//!(__endKeysPattern.Except(__inputKeyList).Any());


                bool _isEnd_APPS = __inputKeyStr.Contains("``y");

                if (_isEnd_APPS) {
                    try {
                        string __QRDataResult = Func.ExtractFromString(__inputKeyStr, _prefix, "``y").FirstOrDefault() ?? "";

                        __inputKeyStr = "";

                        e.Handled = true;

                        __QRDataResult.Replace("!", "1"); //1
                        __QRDataResult.Replace("@", "2"); //2
                        __QRDataResult.Replace("#", "3"); //3
                        __QRDataResult.Replace("$", "4"); //4
                        __QRDataResult.Replace("%", "5"); //5
                        __QRDataResult.Replace("^", "6"); //6
                        __QRDataResult.Replace("&", "7"); //7
                        __QRDataResult.Replace("*", "8"); //8
                        __QRDataResult.Replace("(", "9"); //9
                        __QRDataResult.Replace(")!", "0"); //0

                        __QRDataResult = Func.StringToCaseSensitive(__QRDataResult, false, '-').Replace("`", "");

                        //string __privateKey_apps = "-----BEGIN RSA PRIVATE KEY-----"
                        //    + "MIICXQIBAAKBgQDEbxvoY8sITwkWhK2I8tvo9GXlFGYpM/MHTgF3w5x/N0/DwTGW"
                        //    + "kHoSqLEpAGzP9BfQ1yN+p8CA4AuJWDB0AT27mgnpI8PC6bRPyZIT34IzBriO/HUp"
                        //    + "6+0wo/BiNtNUPFafrGuZZg48wrZIj4dAxeJoQCEi9C8WVwYdMJ5xpu8+WQIDAQAB"
                        //    + "AoGBAJrrHdFrUqac3of533qQPks85FeEfQWlyNdL9/BiPzw9fRTfeqJKE1w/2miB"
                        //    + "w09GLLox0faDiliZWb/Z42y5xdqYb+mISLQL/Br6/Gud6TC8TbpDWu3NeaOaUQnN"
                        //    + "eGZs1zbop1d0sCGqwqrzd9TabjmrpR2LgFF1drkifc1MkkjhAkEA/HkbkCEdFm9f"
                        //    + "toC8/rcJ1joKlHjTcT/BvR7IVhKRhN8ZWur0aOjzNtSf6EXCOyVH5b0NXtrSlWqT"
                        //    + "ngdhkIEYDQJBAMctmEqgjlMsp0o3nPD+6piaidRNNFTR0ok+aF2JmENwprOestto"
                        //    + "cCfMv6yU1OahkUWatbheBG2xdNLQ1eNggH0CQBLwMrUZBsmMCS3zcjnZGQ/MwsZo"
                        //    + "WdQA6FN7X6O1ON0yrwA256aG8teGE4ik0vEE1uPQzpPy7iDvIauU+iiQxnECQHEC"
                        //    + "LaYp8pa+fyxc4W7bM7/h7tHF/Csj4ZB9GDn6F6osAGlpYZGbcAck5JvG1gUFJqeX"
                        //    + "YAN7VIfoZ6A1XSXlWwECQQCvLUsM4gz9wYUvt1GbMok3y+SVGg5bGSK4/e0P6V2E"
                        //    + "2sUg6QuNhpaNgcWzLsKV9F92zGIKcnDX5TWle/WtHOax"
                        //    + "-----END RSA PRIVATE KEY-----";
                        //string _decryptedStr = Share.Helper.API_Cryptography.DecryptAppsQRCode(__privateKey_apps, __QRDataResult);

                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                        string _decryptedStr = _symCrpt.Decrypt(__QRDataResult);

                        //_decryptedStr = "1";
                        //string appsqrcodestr = __repository.SUNAPPS_GetQRCodeData(_decryptedStr);

                        GetFinanceAppsLivePitRequestContentRt _rt = new GetFinanceAppsLivePitRequestContentRt();
                        _rt.pQRCodeID = _decryptedStr;
                        GetFinanceAppsLivePitRequestContentRp _rp = __repository.GetFinanceAppsLivePitRequestContent(_rt);

                        List<FinanceAppQRCodeModel> _list = new List<FinanceAppQRCodeModel>();
                        List<FinanceAppQRCodeDtlModel> _detailList = new List<FinanceAppQRCodeDtlModel>();



                        if (_rp != null && _rp.wLst != null && _rp.wLst.Any()) {
                            int _Seq = 1;
                            foreach (var item in _rp.wLst) {
                                _detailList.Add(new FinanceAppQRCodeDtlModel() {

                                    serviceNo = item.serviceNo,
                                    agentCode = item.agentCode,
                                    agentName = item.agentName,
                                    agentTypeCode = "",
                                    currencyCode = item.currencyCode,
                                    serviceType = item.serviceType,
                                    openType = item.openType,
                                    amount = item.amount,
                                    remarks = item.remarks,
                                    authorName = item.authorName,
                                    agentSysName = item.agentName,
                                    seqNo = _Seq
                                });
                                _Seq++;
                            }

                            var _data = _rp.wLst.FirstOrDefault();

                            _list.Add(new FinanceAppQRCodeModel() {

                                serviceNo = _data.serviceNo,
                                serviceTitle = _data.serviceTitle,
                                companyNo = _data.companyNo,
                                companyName = _data.companyName,
                                reservationType = _data.reservationType,
                                reservationTime = null,
                                expiredAt = null,
                                services = _detailList
                            });

                            string appsqrcodestr = new JavaScriptSerializer().Serialize(_list);
                            appsqrcodestr = appsqrcodestr.Substring(1, appsqrcodestr.Length - 1);
                            appsqrcodestr = appsqrcodestr.Remove(appsqrcodestr.Length - 1);


                            /* result sample from SUNApp*/
                            //string appsqrcodestr = "{'createAreaCode': null, 'createPhoneNo': null,'createAgent': null, 'serviceTitle': '123','serviceNo': 'N8F6G9','companyNo': null,'companyName': null,'services': [{'serviceNo': 'N8F6G9','agentCode': '001組 9999','agentName': '陳大文','reservationType': 1,'reservationTime': null,'currencyCode': 'HKD','authorName': '陳大文','serviceType': 1,'serviceTypeName': '入場','openType':'','amount': '1.0000','remarks': null,'content': '入場 HKD 1 萬','expiredAt': null}]}";


                            if (!appsqrcodestr.Contains("\"status_code\":404") && !appsqrcodestr.StartsWith("[Err]")) {
                                if (__isQREnabled)
                                    __broadcast.SendToChannel("RollsMaryQR_APPS", appsqrcodestr);
                            }
                            else {
                                ShowMessage(DialogType.Error, appsqrcodestr);
                            }


                        }
                        else {
                            ShowMessage(DialogType.Error, "QRCode" + Lang.global_msgErrRecordNotFound);
                        }




                    }
                    catch (Exception ex) {
                        ShowMessage(DialogType.Error, ex.ToString());
                    }





                    /* Sun Finance */

                    //string appsqrcodestr = "{'createAreaCode': null, 'createPhoneNo': null,'createAgent': null, 'serviceTitle': '123','serviceNo': 'N8F6G9','companyNo': null,'companyName': null,'services': [{'serviceNo': 'N8F6G9','agentCode': '001組 9999','agentName': '陳大文','reservationType': 1,'reservationTime': null,'currencyCode': 'HKD','authorName': '陳大文','serviceType': 1,'serviceTypeName': '入場','openType':'','amount': '1.0000','remarks': null,'content': '入場 HKD 1 萬','expiredAt': null}]}";

                    //__broadcast.SendToChannel("RollsMaryQR_APPS", appsqrcodestr);

                    //string __QRDataResult = Func.ExtractFromString(_orgInputKeyStr, _prefix, "``y").FirstOrDefault() ?? "";
                    //string newOdd = __QRDataResult.ToString().Replace("``a", "");
                    //newOdd = newOdd.ToString().Replace("``y", "");

                    //Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                    //_symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                    //string _decryptedStr = _symCrpt.Decrypt(newOdd);


                }
                else if (_isEnd) {
                    try {
                        string __QRDataResult = Func.ExtractFromString(__inputKeyStr, _prefix, "``z").FirstOrDefault() ?? "";

                        __QRDataResult.Replace("!", "1"); //1
                        __QRDataResult.Replace("@", "2"); //2
                        __QRDataResult.Replace("#", "3"); //3
                        __QRDataResult.Replace("$", "4"); //4
                        __QRDataResult.Replace("%", "5"); //5
                        __QRDataResult.Replace("^", "6"); //6
                        __QRDataResult.Replace("&", "7"); //7
                        __QRDataResult.Replace("*", "8"); //8
                        __QRDataResult.Replace("(", "9"); //9
                        __QRDataResult.Replace(")!", "0"); //0

                        if (__inputKeyStr.Length >= 1 && __inputKeyStr.Substring(__inputKeyStr.Length - 1, 1) == "+")
                            __inputKeyStr = __inputKeyStr.Substring(0, __inputKeyStr.Length - 1) + "=";

                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = DbLang.wSalt2;

                        string _decryptedStr = "";


                        _decryptedStr = _symCrpt.Decrypt(Func.StringToCaseSensitive(__QRDataResult, false, '-').Replace("`", ""));


                        //MessageBox.Show(__QRDataResult + "-->" + _decryptedStr);
                        string[] _strArr = _decryptedStr.Split('|');

                        if (_strArr.Length >= 3) {
                            string _agentCode = _strArr[0] + _strArr[1];
                            string _agentName = _strArr[2];

                            if (!string.IsNullOrEmpty(_agentCode)) {
                                //UpdateAgentDataFromInputDevice(_agentCode, _agentName);

                                try {
                                    //string _qrFilePath = AppDomain.CurrentDomain.BaseDirectory + "QRAgent.txt";
                                    //File.WriteAllText(_qrFilePath, _decryptedStr);

                                    if (__isQREnabled)
                                        __broadcast.SendToChannel("RollsMaryQR", _decryptedStr);

                                    //**Need review -> Copy from old source code
                                    //NamedPipeClientStream _client = null;
                                    //StreamWriter _writer = null;
                                    //try {
                                    //    MessageBox.Show("Push: " + _decryptedStr);
                                    //    _client = new NamedPipeClientStream(".", "RollsMaryQRNamedPipeServerStream", PipeDirection.InOut, PipeOptions.Asynchronous);
                                    //    _client.Connect(100);
                                    //    _writer = new StreamWriter(_client);

                                    //    _writer.AutoFlush = true;
                                    //    _writer.WriteLine(_decryptedStr);
                                    //    System.Diagnostics.Debug.WriteLine("-------RollsMaryQRNamedPipeServerStream Sent>> " + _decryptedStr);
                                    //} catch (Exception _ex) {
                                    //      //MessageBox.Show(_ex.Message);
                                    //}
                                    //if (_writer != null) {
                                    //    _writer.Close();
                                    //}
                                    //if (_client != null) {
                                    //    _client.Close();
                                    //}
                                    //**End
                                }
                                catch (Exception _ex) {
                                    //ShowMessage(DialogType.Error, _ex.Message);
                                }
                            }
                        }
                    }
                    catch (Exception _ex) {
                        //ShowMessage(DialogType.Error, _ex.Message);
                    }

                    __inputKeyStr = "";//new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0 };

                    e.Handled = true;
                }
                else if (_isStart) {
                    if (__inputKeyStr.Length >= 3)
                        if (__inputKeyStr.Substring(__inputKeyStr.Length - 3, 3) == _prefix)
                            __QRCodeStartInputTime = DateTime.Now;

                    //Expire and release if QR code input time > 5 seconds 
                    if (__QRCodeStartInputTime.AddSeconds(10) < DateTime.Now) {
                        __inputKeyStr = "";//new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0 };                        
                    }

                    e.Handled = true;
                    //wait end pattern 
                }
                else {
                    if (e.KeyCode == System.Windows.Forms.Keys.Capital)
                        __inputKeyStr += "^";

                    if (e.KeyCode == System.Windows.Forms.Keys.LShiftKey || e.KeyCode == System.Windows.Forms.Keys.RShiftKey) {
                        __inputKeyStr += "*";
                    }
                    if (__inputKeyStr.Count() > 4)
                        __inputKeyStr = __inputKeyStr.Remove(0, 1);
                }
            }
            catch (Exception _ex) {
                //MessageBox.Show(_ex.Message);
            }

            //Log(string.Format("KeyDown  \t\t {0}\n", e.KeyCode));
        }

        private void InitApplicationInstanceMessage(XDTransportMode mode) {
            if (__listener != null) {
                // ensure we dispose any previous listeners, dispose should aways be
                // called on IDisposable objects when we are done with it to avoid leaks
                __listener.Dispose();
            }

            // creates an instance of the IXDListener object using the given implementation  
            __listener = XDListener.CreateListener(mode);

            // attach the message handler
            __listener.MessageReceived += new XDListener.XDMessageHandler(OnMessageReceived);

            // create an instance of IXDBroadcast using the given mode, 
            // note IXDBroadcast does not implement IDisposable
            __broadcast = XDBroadcast.CreateBroadcast(mode, false);
        }

        private async void UpdateAgentDataFromInputDevice(string pAgentCode, string pAgentName, bool pCheckCardCode = true) {
            await Task.Delay(1);

            try {
                PushDataToMonitor(pAgentCode, pAgentName);

                Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
                        (ThreadStart)delegate () {
                            if (CurrentView != null && CurrentView.DataContext != null) {
                                ViewModelBase _vm = CurrentView.DataContext as ViewModelBase;

                                if (_vm != null) {
                                    Console.WriteLine("Send --------------------------------------------------------" + _vm.TypeKey);
                                    if (!string.IsNullOrEmpty(_vm.TypeKey)) {
                                        Messenger.Default.Send(new CounterCardReadMessage() {
                                            wAgentCode = pAgentCode,
                                            wAgentCName = pAgentName
                                        }, _vm.TypeKey);
                                    }
                                }
                            }

                            if (CurrentView == null || CurrentView.GetType().Name != "CounterRollingView") {
                                if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.AgentData == null ||
                                (UcAgentCdVMCardReader.AgentData.wAgentCode_Old != pAgentCode && UcAgentCdVMCardReader.AgentData.wAgentCode + UcAgentCdVMCardReader.wCardCode != pAgentCode)) {

                                    if (UcAgentCdVMCardReader != null) {
                                        UcAgentCdVMCardReader.PropertyChanged -= UcAgentCdVMCardReader_PropertyChanged;
                                    }
                                    UcAgentCdVMCardReader = new UcAgentViewModel() { wAgentCode = pAgentCode, wAgentCName = pAgentName, isUseCardCode = true, wIsEnabled = false };
                                    UcAgentCdVMCardReader.PropertyChanged += UcAgentCdVMCardReader_PropertyChanged;


                                    RefreshCardReadBarData(pCheckCardCode);
                                }
                            }
                        }
                );
            }
            catch (Exception _ex) {
                MessageBox.Show(_ex.Message);
            }
        }

        private void OnKeyUp(object sender, System.Windows.Forms.KeyEventArgs e) {
            //Log(string.Format("KeyUp  \t\t {0}\n", e.KeyCode));
        }

        private void HookManager_KeyPress(object sender, System.Windows.Forms.KeyPressEventArgs e) {
            //try {
            //    if (e == null)
            //        return;

            //    __inputKeyStr += e.KeyChar;

            //    if (e.KeyChar == '`') {
            //        e.Handled = true;//Func.GetCharFromFormsKeyEvent(e));
            //    //} else if (e.KeyChar == 'A' || e.KeyChar == 'a') {
            //    //    if (__inputKeyStr.Length >= 2) {
            //    //        if (__inputKeyStr.Substring(__inputKeyStr.Length - 2, 2) == "``") {
            //    //            e.Handled = true;
            //    //        }
            //    //    }
            //    } else if (__inputKeyStr.Contains("``a")) {
            //        e.Handled = true;
            //    }

            //    return;


            //    bool _isStart = __inputKeyStr.Contains("``a");//!(__startKeysPayttern.Except(__inputKeyList).Any());
            //    bool _isEnd = __inputKeyStr.Contains("``z");//!(__endKeysPattern.Except(__inputKeyList).Any());

            //    if (_isEnd) {
            //        string __QRDataResult = Func.ExtractFromString(__inputKeyStr, "``a", "``z").FirstOrDefault() ?? "";

            //        __QRDataResult.Replace("!", "1"); //1
            //        __QRDataResult.Replace("@", "2"); //2
            //        __QRDataResult.Replace("#", "3"); //3
            //        __QRDataResult.Replace("$", "4"); //4
            //        __QRDataResult.Replace("%", "5"); //5
            //        __QRDataResult.Replace("^", "6"); //6
            //        __QRDataResult.Replace("&", "7"); //7
            //        __QRDataResult.Replace("*", "8"); //8
            //        __QRDataResult.Replace("(", "9"); //9
            //        __QRDataResult.Replace(")!", "0"); //0

            //        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //        _symCrpt.Salt = DbLang.wSalt2;

            //        string _decryptedStr = _symCrpt.Decrypt(Func.StringToCaseSensitive(__QRDataResult, false, '-').Replace("`", ""));

            //        //MessageBox.Show(__QRDataResult + "-->" + _decryptedStr);
            //        string[] _strArr = _decryptedStr.Split('|');

            //        if (_strArr.Length == 3) {
            //            string _agentName = string.Empty;
            //            string _agentNo = string.Empty;

            //            if (!string.IsNullOrEmpty(_agentNo)) {
            //                PushDataToMonitor(_agentNo, _agentName);

            //                Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
            //                        (ThreadStart)delegate () {
            //                            if (CurrentView != null && CurrentView.DataContext != null) {
            //                                ViewModelBase _vm = CurrentView.DataContext as ViewModelBase;

            //                                if (_vm != null) {
            //                                    Console.WriteLine("Send --------------------------------------------------------" + _vm.TypeKey);
            //                                    if (!string.IsNullOrEmpty(_vm.TypeKey)) {
            //                                        Messenger.Default.Send(new CounterCardReadMessage() {
            //                                            wAgentCode = _agentNo,
            //                                            wAgentCName = _agentName
            //                                        }, _vm.TypeKey);
            //                                    }
            //                                }
            //                            }

            //                            if (CurrentView == null || CurrentView.GetType().Name != "CounterRollingView") {
            //                                if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.AgentData == null || UcAgentCdVMCardReader.AgentData.wAgentCode_Old != _agentNo) {
            //                                    UcAgentCdVMCardReader = new UcAgentViewModel() { wAgentCode = _agentNo, wAgentCName = _agentName, isUseCardCode = true, wIsEnabled = false };

            //                                    RefreshCardReadBarData();
            //                                }
            //                            }
            //                        }
            //                );
            //            }
            //        }

            //        __inputKeyStr = "";//new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0 };

            //    } else if (_isStart) {
            //        if (__inputKeyStr.Length >= 3)
            //            if (__inputKeyStr.Substring(__inputKeyStr.Length - 3, 3) == "``a")
            //                __QRCodeStartInputTime = DateTime.Now;

            //        //Expire and release if QR code input time > 5 seconds 
            //        if (__QRCodeStartInputTime.AddSeconds(5) < DateTime.Now) {
            //            __inputKeyStr = "";//new List<System.Windows.Forms.Keys>() { System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0, System.Windows.Forms.Keys.D0 };                        
            //        }

            //        //wait end pattern 
            //    } else {
            //        if (__inputKeyStr.Count() > 4)
            //            __inputKeyStr = __inputKeyStr.Remove(0, 1);
            //    }
            //} catch (Exception _ex) {
            //    MessageBox.Show(_ex.Message);
            //}
            //Log(string.Format("KeyPress \t\t {0}\n", e.KeyChar));
        }

        private async void StartCageCardRead() {
            await Task.Run(async () => {
                while (LoginInfo.wIsCounter) {
                    await Task.Delay(1000);
                    if (!SysInfo.CardReaderAgentBusy) {
                        SysInfo.CardReaderAgentBusy = true;

                        string _agentName = string.Empty;
                        string _agentNo = string.Empty;
                        // string _cardNum = string.Empty;

                        try {
                            using (CardReader _c = new CardReader()) {
                                long _DetectCardResult = 0;
                                Display = "DetectCard";
                                var _tmp = _c.DetectCard(null, true, false);
                                Display = "END DetectCard";
                                await Task.Delay(100);

                                //  Display = "RESULT<" + _c.FState + " to " + _c.TState + ">" + _c.DetectReaderName;

                                _DetectCardResult = (long)_tmp;

                                if (_DetectCardResult == 0 /*&& (CurrentView == null || CurrentView.GetType().Name != "CounterRollingView")*/) {
                                    //_c.SetBuzzer(false);

                                    string _errMsg = "";

                                    _agentName = _c.ReadName(ref _errMsg);

                                    // Display = "AGENT: " + _agentName;
                                    await Task.Delay(200);
                                    _agentNo = _c.ReadCode(CardReader.ENUM_CODE_TYPE.AGENT, ref _errMsg, false);
                                    // Display = "AGENT NO: " + _agentNo;
                                    await Task.Delay(200);
                                    //if (_agentNo == "")
                                    //    _cardNum = _c.ReadCardNum(ref _errMsg);

                                    if (_errMsg == "") {
                                        if (!string.IsNullOrEmpty(_agentNo)) {
                                            //Display = "PUSH MON";
                                            PushDataToMonitor(_agentNo, _agentName);
                                            //Display = "END PUSH MON";

                                            Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
                                                    (ThreadStart)delegate () {
                                                        if (CurrentView != null && CurrentView.DataContext != null) {
                                                            ViewModelBase _vm = CurrentView.DataContext as ViewModelBase;

                                                            if (_vm != null) {
                                                                Console.WriteLine("Send --------------------------------------------------------" + _vm.TypeKey);
                                                                if (!string.IsNullOrEmpty(_vm.TypeKey)) {
                                                                    Messenger.Default.Send(new CounterCardReadMessage() {
                                                                        wAgentCode = _agentNo,
                                                                        wAgentCName = _agentName
                                                                    }, _vm.TypeKey);
                                                                }
                                                            }
                                                        }

                                                        if (CurrentView == null || CurrentView.GetType().Name != "CounterRollingView") {
                                                            if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.AgentData == null || UcAgentCdVMCardReader.AgentData.wAgentCode_Old != _agentNo) {
                                                                if (UcAgentCdVMCardReader != null) {
                                                                    UcAgentCdVMCardReader.PropertyChanged -= UcAgentCdVMCardReader_PropertyChanged;
                                                                }
                                                                UcAgentCdVMCardReader = new UcAgentViewModel() { wAgentCode = _agentNo, wAgentCName = _agentName, isUseCardCode = true, wIsEnabled = false };
                                                                UcAgentCdVMCardReader.PropertyChanged += UcAgentCdVMCardReader_PropertyChanged;
                                                                //UcAgentCdVMCardReader.OnGetAgentCommand(_agentNo);
                                                                // Display = "RefreshCardReadBarData";
                                                                //await Task.Delay(200);
                                                                RefreshCardReadBarData();
                                                                // Display = "END RefreshCardReadBarData";
                                                                // await Task.Delay(200);
                                                            }
                                                            else if (UcAgentCdVMCardReader.AgentData.wAgentCode_Old == _agentNo) {
                                                                PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                                                                    pdevice = LoginInfo.wDevice,
                                                                    ptoken = "",
                                                                    wAccountType = UcAgentCdVMCardReader.AgentData.wAccountType,
                                                                    wAgentCodeIn = UcAgentCdVMCardReader.AgentData.wAgentCodeIn,
                                                                    wAgentCode = UcAgentCdVMCardReader.wAgentCode,
                                                                    wCName = UcAgentCdVMCardReader.AgentData.wCName,
                                                                    pGender = UcAgentCdVMCardReader.AgentData.wSex.ToString(),
                                                                    wLanguage = UcAgentCdVMCardReader.AgentData.wLang1,
                                                                    pAgentType_AP = "A"

                                                                });
                                                            }
                                                        }
                                                    }
                                            );
                                        }
                                        else {
                                            // ShowMessage(DialogType.Error, Lang.global_txtRead + Lang.global_txtCannotAchieve + Lang.global_txtAgent + Lang.global_txtCard + "\r\n" + "(" + CardReader.CardReaderName + ")" + ": " + _errMsg);
                                        }
                                    }
                                    else {
                                        if (_DetectCardResult == 0x80100009 && !__cardReaderInited) {
                                            _c.InitDevice(0.ToString());
                                            __cardReaderInited = true;
                                        }
                                    }
                                }
                            }
                        }
                        catch (Exception _ex) {
                            ShowMessage(DialogType.Error, Lang.global_txtRead + Lang.global_txtCannotAchieve + Lang.global_txtAgent + Lang.global_txtCard + ": " + _ex.Message);
                        }
                        finally {
                            //Display = "END LOOP ONCE";
                            SysInfo.CardReaderAgentBusy = false;
                        }

                        await Task.Delay(400);
                    }
                }
            });
        }

        //private void StartListenQRNamedPipeServerStream() {
        //    NamedPipeServerStream _pipeServer = null;
        //    __isQRDataNamedPipeServerStreamStarted = true;
        //    Task.Run(() => {
        //        try {
        //            if (_pipeServer == null) {
        //                _pipeServer = new NamedPipeServerStream("RollsMaryQRNamedPipeServerStream", PipeDirection.InOut, 5);
        //            }

        //            while (__isQRDataNamedPipeServerStreamStarted) {
        //                _pipeServer.WaitForConnection();
        //                StreamReader _reader = new StreamReader(_pipeServer);
        //                string _qrDataStr = _reader.ReadLine();

        //                System.Diagnostics.Debug.WriteLine("-------RollsMaryQRNamedPipeServerStream Received>> " + _qrDataStr);
        //                MessageBox.Show("Received: " + _qrDataStr);

        //                if (!string.IsNullOrEmpty(_qrDataStr)) {
        //                    try {
        //                        string[] _strArr = _qrDataStr.Split('|');

        //                        if (_strArr.Length == 3) {
        //                            string _agentCode = _strArr[0] + _strArr[1];
        //                            string _agentName = _strArr[2];

        //                            if (!string.IsNullOrEmpty(_agentCode)) {
        //                                if (UcAgentCdVMCardReader == null || UcAgentCdVMCardReader.wAgentCode != _agentCode || UcAgentCdVMCardReader.wAgentCName != _agentName)
        //                                    UpdateAgentDataFromInputDevice(_agentCode, _agentName);
        //                            }
        //                        }
        //                    } catch (Exception _ex) {
        //                        MessageBox.Show(_ex.Message);
        //                    }
        //                }

        //                _pipeServer.Disconnect();
        //            }
        //        } catch (Exception _ex) {
        //            MessageBox.Show(_ex.Message);
        //        }
        //    });
        //}

        private void StopListenWindowsMessage() {
            __isQRDataNamedPipeServerStreamStarted = false;
        }

        private void UcAgentCdVMCardReader_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                    pdevice = LoginInfo.wDevice,
                    ptoken = "",
                    wAccountType = UcAgentCdVMCardReader.AgentData.wAccountType,
                    wAgentCodeIn = UcAgentCdVMCardReader.AgentData.wAgentCodeIn,
                    wAgentCode = UcAgentCdVMCardReader.wAgentCode,
                    wCName = UcAgentCdVMCardReader.AgentData.wCName,
                    pGender = UcAgentCdVMCardReader.AgentData.wSex.ToString(),
                    wLanguage = UcAgentCdVMCardReader.AgentData.wLang1,
                    pAgentType_AP = "A"

                });
            }
        }

        private void PushDataToMonitor(string pAgentNo, string pAgentName) {
            Task.Run(async () => {
                await Task.Delay(1);

                Func.SendMoniterMessage(new DualMonDataModel() {
                    wType = "ROLLING",
                    wAgentCode = pAgentNo,
                    wAgentCName = pAgentName
                });
            });
        }

        private void RefreshCardReadBarData(bool pCheckCardCode = true) {
            Task.Run(async () => {
                await Task.Delay(1);

                if (pCheckCardCode) {
                    UcAgentCdVMCardReader.GetCardCode();
                }

                UcAgentCdVMCardReader.GetAgentInfo();
            });
        }

        private void Variable_GlobalPropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == Variable.Type.TypeKeyIsBusy.ToString()) {
                AllowButtonBar = !Variable.TypeKeyIsBusy;
            }
            else if (e.PropertyName == Variable.Type.TypeKeyIsTaskInProgress.ToString()) {
                List<TypeKeyTaskModel> _lst = Variable.TypeKeyIsTaskInProgressDict.SelectMany(s => s.Value).ToList();
                TaskBoardVM.TypeKeyTaskDataList = _lst;
                TaskBoardVM.TaskLastUpdate = DateTime.Now;
            }
        }

        public MenuViewModel __menuList;

        public MenuViewModel MenuList { get { return __menuList ?? new MenuViewModel(); } }

        #region getters and setters

        private bool __tracing = false;

        public bool Tracing {
            get { return __tracing; }
            set { Set(() => Tracing, ref __tracing, value); }
        }


        private bool __signalRConnected = false;

        public bool SignalRConnected {
            get { return __signalRConnected; }
            set { Set(() => SignalRConnected, ref __signalRConnected, value); }
        }

        private UcAgentViewModel __UcAgentCdVMCardReader;

        public UcAgentViewModel UcAgentCdVMCardReader {
            get {
                // //For Testing
                //if (__UcAgentCdVMCardReader == null) {
                //    __UcAgentCdVMCardReader = new UcAgentViewModel(ViewModelCode.AGENT_SUMMARY);
                //    __UcAgentCdVMCardReader.wAgentCodeText = Lang.mAgent;
                //    __UcAgentCdVMCardReader.wAgentCode = "AA1";
                //    __UcAgentCdVMCardReader.OnGetAgentCommand("AA1");
                //}
                return __UcAgentCdVMCardReader;
            }
            set { Set(() => UcAgentCdVMCardReader, ref __UcAgentCdVMCardReader, value); }
        }

        public RelayCommand SetDefaultStaffCardCommand { get; private set; }

        public RelayCommand ShiftCutCommand { get; private set; }

        public RelayCommand AgentSummaryLightClickCommand { get; private set; }

        public RelayCommand NavHistoryClickCommand { get; private set; }

        public RelayCommand AddNewIOUCommand { get; private set; }

        public RelayCommand Call_FinancialCentreCommand { get; private set; }

        public RelayCommand QR_AddNewIOUCommand { get; private set; }

        public RelayCommand QR_Call_FinancialCentreCommand { get; private set; }

        public RelayCommand QR_Call_RollingCentreCommand { get; private set; }

        public RelayCommand QR_Call_SettlementCommand { get; private set; }


        public RelayCommand ClearAgentFromCardReader { get; private set; }

        public RelayCommand RedirectCounterRolling { get; private set; }

        public BaseCore CurrentView {
            get { return __currentView; }
            private set {
                Set(() => CurrentView, ref __currentView, value);
                ReBindingView();
            }
        }

        public BaseCore AgentSummarySearchControl {
            get { return __agentSummarySearchControl; }
            private set {
                Set(() => AgentSummarySearchControl, ref __agentSummarySearchControl, value);
            }
        }

        public BaseCore AgentSummaryLightControl {
            get { return __agentSummaryLightControl; }
            private set {
                Set(() => AgentSummaryLightControl, ref __agentSummaryLightControl, value);
            }
        }

        private bool __showAgentSummaryLight = false;

        public bool ShowAgentSummaryLight {
            get { return __showAgentSummaryLight; }
            set {
                Set(() => ShowAgentSummaryLight, ref __showAgentSummaryLight, value);
            }
        }

        private bool __showNavHistory = false;

        public bool ShowNavHistory {
            get { return __showNavHistory; }
            set {
                Set(() => ShowNavHistory, ref __showNavHistory, value);
            }
        }

        private SUNAppQRCodeDtlModel __sunAppsQRCodeVlaue;

        public SUNAppQRCodeDtlModel SunAppsQRCodeVlaue {
            get { return __sunAppsQRCodeVlaue; }
            set {
                Set(() => SunAppsQRCodeVlaue, ref __sunAppsQRCodeVlaue, value);
            }
        }

        private string __QRCodeRemark = "";

        public string QRCodeRemark {
            get { return __QRCodeRemark; }
            set {
                Set(() => QRCodeRemark, ref __QRCodeRemark, value);
            }
        }

        private string __showQRCodeBtnValue = "";

        public string ShowQRCodeBtnValue {
            get { return __showQRCodeBtnValue; }
            set {
                Set(() => ShowQRCodeBtnValue, ref __showQRCodeBtnValue, value);
            }
        }

        private bool __showQRCodeBtn = false;

        public bool ShowQRCodeBtn {
            get { return __showQRCodeBtn; }
            set {
                Set(() => ShowQRCodeBtn, ref __showQRCodeBtn, value);
            }
        }

        private bool __showCardReaderBtn = true;

        public bool ShowCardReaderBtn {
            get { return __showCardReaderBtn; }
            set {
                Set(() => ShowCardReaderBtn, ref __showCardReaderBtn, value);
            }
        }

        public AgentNavigateHistoryViewModel AgentNavigateHistoryViewModel {
            get { return __agentNavigateHistoryViewModel; }
            private set {
                Set(() => AgentNavigateHistoryViewModel, ref __agentNavigateHistoryViewModel, value);
            }
        }

        public NavigateHistoryViewModel NavigateHistoryViewModel {
            get { return __navigateHistoryViewModel; }
            private set {
                Set(() => NavigateHistoryViewModel, ref __navigateHistoryViewModel, value);
            }
        }

        public NavigationBarViewModel NavigationBarViewModel {
            get { return __navigationBarViewModel; }
            private set {
                Set(() => NavigationBarViewModel, ref __navigationBarViewModel, value);
            }
        }

        private TaskBoardViewModel __taskBoardVM = null;

        public TaskBoardViewModel TaskBoardVM {
            get {
                if (__taskBoardVM == null)
                    __taskBoardVM = new TaskBoardViewModel();

                return __taskBoardVM;
            }
        }

        private CiscoBarViewModel __ciscoBarVM = null;

        public CiscoBarViewModel CiscoBarVM {
            get {
                if (__ciscoBarVM == null)
                    __ciscoBarVM = new CiscoBarViewModel();

                return __ciscoBarVM;
            }
        }

        public SearchDepositViewModel SearchDepositVM {
            get {
                return __searchDepositVM ?? new SearchDepositViewModel();
            }
        }

        public SearchMarkerViewModel SearchMarkerVM {
            get {
                return __searchMarkerVM ?? new SearchMarkerViewModel();
            }
        }

        public SearchCRMBookingViewModel SearchCRMBookingVM {
            get {
                return __searchCRMBookingVM ?? new SearchCRMBookingViewModel();
            }
        }


        private string __appTitle = ConstantString.APP_TITLE + " " + SysInfo.SysVer + " (" + SysInfo.STR_ENDPOINT + ")"
            + (!string.IsNullOrEmpty(LoginInfo.TelExt) ? (" " + Lang.global_txtTelExtIn + ": " + LoginInfo.TelExt) : "") + (!string.IsNullOrEmpty(LoginInfo.wExt) ? (" " + Lang.global_txtTelExtOut + ": " + LoginInfo.wExt) : "")
            + (!string.IsNullOrEmpty(LoginInfo.wDevice) ? (" " + Lang.txtDeviceID + ": " + LoginInfo.wDevice) : "");

        public string AppTitle {
            get { return __appTitle; }
            set { Set(() => AppTitle, ref __appTitle, value); }
        }

        private bool __allowButtonBar = true;

        public bool AllowButtonBar {
            get { return __allowButtonBar; }
            set { Set(() => AllowButtonBar, ref __allowButtonBar, value); }
        }

        private int __remoteRollingCnt = 0;

        public int RemoteRollingCnt {
            get { return __remoteRollingCnt; }
            set { Set(() => RemoteRollingCnt, ref __remoteRollingCnt, value); RaisePropertyChanged("RemoteRollingStr"); }
        }

        private string __remoteRollingStr = "";

        public string RemoteRollingStr {
            get { return Lang.txtRemoteRolling + "(" + __remoteRollingCnt.ToString() + ")"; }
            set { Set(() => RemoteRollingStr, ref __remoteRollingStr, value); }
        }

        private int __cashTransferRefundCnt = 0;

        public int CashTransferRefundCnt {
            get { return __cashTransferRefundCnt; }
            set { Set(() => CashTransferRefundCnt, ref __cashTransferRefundCnt, value); }
        }

        private int __agentApplicationCnt = 0;

        public int AgentApplicationCnt {
            get { return __agentApplicationCnt; }
            set { Set(() => AgentApplicationCnt, ref __agentApplicationCnt, value); }
        }

        private int __pitCnt = 0;

        public int PitCnt {
            get { return __pitCnt; }
            set { Set(() => PitCnt, ref __pitCnt, value); }
        }

        private int __CFAPPCnt = 0;

        public int CFAPPCnt {
            get { return __CFAPPCnt; }
            set { Set(() => CFAPPCnt, ref __CFAPPCnt, value); }
        }

        private int __IRAPPCnt = 0;

        public int IRAPPCnt {
            get { return __IRAPPCnt; }
            set { Set(() => IRAPPCnt, ref __IRAPPCnt, value); }
        }

        private int __exchangeCnt = 0;

        public int ExchangeCnt {
            get { return __exchangeCnt; }
            set { Set(() => ExchangeCnt, ref __exchangeCnt, value); }
        }

        private int __PokerTranCentreCnt = 0;

        public int PokerTranCentreCnt {
            get { return __PokerTranCentreCnt; }
            set { Set(() => PokerTranCentreCnt, ref __PokerTranCentreCnt, value); }
        }

        private int __HoldChipTranCnt = 0;

        public int HoldChipTranCnt {
            get { return __HoldChipTranCnt; }
            set { Set(() => HoldChipTranCnt, ref __HoldChipTranCnt, value); }
        }

        private int __PokerAgentRollLstCnt = 0;

        public int PokerAgentRollLstCnt {
            get { return __PokerAgentRollLstCnt; }
            set { Set(() => PokerAgentRollLstCnt, ref __PokerAgentRollLstCnt, value); }
        }

        private int __teleBCnt = 0;

        public int TeleBCnt {
            get { return __teleBCnt; }
            set { Set(() => TeleBCnt, ref __teleBCnt, value); }
        }

        private int __SCMv3TelbApprovalDtlCnt = 0;

        public int SCMv3TelbApprovalDtlCnt {
            get { return __SCMv3TelbApprovalDtlCnt; }
            set { Set(() => SCMv3TelbApprovalDtlCnt, ref __SCMv3TelbApprovalDtlCnt, value); }
        }

        private int __SCMv3TelebTranLstCnt = 0;

        public int SCMv3TelebTranLstCnt {
            get { return __SCMv3TelebTranLstCnt; }
            set { Set(() => SCMv3TelebTranLstCnt, ref __SCMv3TelebTranLstCnt, value); }
        }

        private int __telbV2Cnt = 0;

        public int TelbV2Cnt {
            get { return __telbV2Cnt; }
            set { Set(() => TelbV2Cnt, ref __telbV2Cnt, value); }
        }

        private int __CustExtRollCnt = 0;

        public int CustExtRollCnt {
            get { return __CustExtRollCnt; }
            set { Set(() => CustExtRollCnt, ref __CustExtRollCnt, value); }
        }

        private string __compNameStr = (LoginInfo.wLineGrp != "" ? "(" + LoginInfo.wLineGrp + ")" : "") + LoginInfo.wCageCName;//"星際"; //will change to LoginInfo after login is ready

        public string CompNameStr {
            get { return __compNameStr; }
            set { Set(() => CompNameStr, ref __compNameStr, value); }
        }

        private SolidColorBrush __cashTransferRefundBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush CashTransferRefundBtnForegroundColor {
            get { return __cashTransferRefundBtnForegroundColor; }
            set { Set(() => CashTransferRefundBtnForegroundColor, ref __cashTransferRefundBtnForegroundColor, value); }
        }

        private SolidColorBrush __cashTransferRefundBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush CashTransferRefundBtnBackgroundColor {
            get { return __cashTransferRefundBtnBackgroundColor; }
            set { Set(() => CashTransferRefundBtnBackgroundColor, ref __cashTransferRefundBtnBackgroundColor, value); }
        }

        private SolidColorBrush __agentApplicationBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush AgentApplicationBtnForegroundColor {
            get { return __agentApplicationBtnForegroundColor; }
            set { Set(() => AgentApplicationBtnForegroundColor, ref __agentApplicationBtnForegroundColor, value); }
        }

        private SolidColorBrush __agentApplicationBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush AgentApplicationBtnBackgroundColor {
            get { return __agentApplicationBtnBackgroundColor; }
            set { Set(() => AgentApplicationBtnBackgroundColor, ref __agentApplicationBtnBackgroundColor, value); }
        }

        private SolidColorBrush __pitBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush PitBtnForegroundColor {
            get { return __pitBtnForegroundColor; }
            set { Set(() => PitBtnForegroundColor, ref __pitBtnForegroundColor, value); }
        }

        private SolidColorBrush __pitBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush PitBtnBackgroundColor {
            get { return __pitBtnBackgroundColor; }
            set { Set(() => PitBtnBackgroundColor, ref __pitBtnBackgroundColor, value); }
        }

        private SolidColorBrush __CFAPPBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush CFAPPBtnForegroundColor {
            get { return __CFAPPBtnForegroundColor; }
            set { Set(() => CFAPPBtnForegroundColor, ref __CFAPPBtnForegroundColor, value); }
        }

        private SolidColorBrush __CFAPPBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush CFAPPBtnBackgroundColor {
            get { return __CFAPPBtnBackgroundColor; }
            set { Set(() => CFAPPBtnBackgroundColor, ref __CFAPPBtnBackgroundColor, value); }
        }

        private SolidColorBrush __IRAPPBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush IRAPPBtnForegroundColor {
            get { return __IRAPPBtnForegroundColor; }
            set { Set(() => IRAPPBtnForegroundColor, ref __IRAPPBtnForegroundColor, value); }
        }

        private SolidColorBrush __IRAPPBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush IRAPPBtnBackgroundColor {
            get { return __IRAPPBtnBackgroundColor; }
            set { Set(() => IRAPPBtnBackgroundColor, ref __IRAPPBtnBackgroundColor, value); }
        }

        private SolidColorBrush __exchangeBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush ExchangeBtnForegroundColor {
            get { return __exchangeBtnForegroundColor; }
            set { Set(() => ExchangeBtnForegroundColor, ref __exchangeBtnForegroundColor, value); }
        }

        private SolidColorBrush __exchangeBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush ExchangeBtnBackgroundColor {
            get { return __exchangeBtnBackgroundColor; }
            set { Set(() => ExchangeBtnBackgroundColor, ref __exchangeBtnBackgroundColor, value); }
        }

        private SolidColorBrush __PokerTranCentreBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush PokerTranCentreBtnForegroundColor {
            get { return __PokerTranCentreBtnForegroundColor; }
            set { Set(() => PokerTranCentreBtnForegroundColor, ref __PokerTranCentreBtnForegroundColor, value); }
        }

        private SolidColorBrush __PokerTranCentreBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush PokerTranCentreBtnBackgroundColor {
            get { return __PokerTranCentreBtnBackgroundColor; }
            set { Set(() => PokerTranCentreBtnBackgroundColor, ref __PokerTranCentreBtnBackgroundColor, value); }
        }

        private SolidColorBrush __HoldChipTranBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush HoldChipTranBtnForegroundColor {
            get { return __HoldChipTranBtnForegroundColor; }
            set { Set(() => HoldChipTranBtnForegroundColor, ref __HoldChipTranBtnForegroundColor, value); }
        }

        private SolidColorBrush __HoldChipTranBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush HoldChipTranBtnBackgroundColor {
            get { return __HoldChipTranBtnBackgroundColor; }
            set { Set(() => HoldChipTranBtnBackgroundColor, ref __HoldChipTranBtnBackgroundColor, value); }
        }

        private SolidColorBrush __PokerAgentRollLstBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush PokerAgentRollLstBtnForegroundColor {
            get { return __PokerAgentRollLstBtnForegroundColor; }
            set { Set(() => PokerAgentRollLstBtnForegroundColor, ref __PokerAgentRollLstBtnForegroundColor, value); }
        }

        private SolidColorBrush __PokerAgentRollLstBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush PokerAgentRollLstBtnBackgroundColor {
            get { return __PokerAgentRollLstBtnBackgroundColor; }
            set { Set(() => PokerAgentRollLstBtnBackgroundColor, ref __PokerAgentRollLstBtnBackgroundColor, value); }
        }


        private SolidColorBrush __telebetBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush TelebetBtnForegroundColor {
            get { return __telebetBtnForegroundColor; }
            set { Set(() => TelebetBtnForegroundColor, ref __telebetBtnForegroundColor, value); }
        }

        private SolidColorBrush __telebetBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush TelebetBtnBackgroundColor {
            get { return __telebetBtnBackgroundColor; }
            set { Set(() => TelebetBtnBackgroundColor, ref __telebetBtnBackgroundColor, value); }
        }

        private SolidColorBrush __SCMv3TelbApprovalDtlBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush SCMv3TelbApprovalDtlBtnForegroundColor {
            get { return __SCMv3TelbApprovalDtlBtnForegroundColor; }
            set { Set(() => SCMv3TelbApprovalDtlBtnForegroundColor, ref __SCMv3TelbApprovalDtlBtnForegroundColor, value); }
        }

        private SolidColorBrush __SCMv3TelbApprovalDtlBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush SCMv3TelbApprovalDtlBtnBackgroundColor {
            get { return __SCMv3TelbApprovalDtlBtnBackgroundColor; }
            set { Set(() => SCMv3TelbApprovalDtlBtnBackgroundColor, ref __SCMv3TelbApprovalDtlBtnBackgroundColor, value); }
        }

        private SolidColorBrush __SCMv3TelebTranLstBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush SCMv3TelebTranLstBtnForegroundColor {
            get { return __SCMv3TelebTranLstBtnForegroundColor; }
            set { Set(() => SCMv3TelebTranLstBtnForegroundColor, ref __SCMv3TelebTranLstBtnForegroundColor, value); }
        }

        private SolidColorBrush __SCMv3TelebTranLstBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush SCMv3TelebTranLstBtnBackgroundColor {
            get { return __SCMv3TelebTranLstBtnBackgroundColor; }
            set { Set(() => SCMv3TelebTranLstBtnBackgroundColor, ref __SCMv3TelebTranLstBtnBackgroundColor, value); }
        }

        private SolidColorBrush __telebetV2BtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush TelebetV2BtnForegroundColor {
            get { return __telebetV2BtnForegroundColor; }
            set { Set(() => TelebetV2BtnForegroundColor, ref __telebetV2BtnForegroundColor, value); }
        }

        private SolidColorBrush __telebetV2BtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush TelebetV2BtnBackgroundColor {
            get { return __telebetV2BtnBackgroundColor; }
            set { Set(() => TelebetV2BtnBackgroundColor, ref __telebetV2BtnBackgroundColor, value); }
        }

        private SolidColorBrush __CustExtRollBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush CustExtRollBtnForegroundColor {
            get { return __CustExtRollBtnForegroundColor; }
            set { Set(() => CustExtRollBtnForegroundColor, ref __CustExtRollBtnForegroundColor, value); }
        }

        private SolidColorBrush __CustExtRollBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush CustExtRollBtnBackgroundColor {
            get { return __CustExtRollBtnBackgroundColor; }
            set { Set(() => CustExtRollBtnBackgroundColor, ref __CustExtRollBtnBackgroundColor, value); }
        }

        private SolidColorBrush __deptNotificationBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush DeptNotificationBtnForegroundColor {
            get { return __deptNotificationBtnForegroundColor; }
            set { Set(() => DeptNotificationBtnForegroundColor, ref __deptNotificationBtnForegroundColor, value); }
        }

        private SolidColorBrush __deptNotificationBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush DeptNotificationBtnBackgroundColor {
            get { return __deptNotificationBtnBackgroundColor; }
            set { Set(() => DeptNotificationBtnBackgroundColor, ref __deptNotificationBtnBackgroundColor, value); }
        }

        private string __compCurrencyStr = LoginInfo.wCurrCode;//"HKD"; //will change to LoginInfo after login is ready

        public string CompCurrencyStr {
            get { return __compCurrencyStr; }
            set { Set(() => CompCurrencyStr, ref __compCurrencyStr, value); }
        }

        private string __compDateStr = "";

        public string CompDateStr {
            get {
                string _rtn = "";
                if (string.IsNullOrEmpty(__compDateStr)) {
                    if (LoginInfo.wInputDate != null)
                        _rtn = (((DateTime)LoginInfo.wInputDate).ToString(ConstantString.STR_DATE));
                }
                else
                    _rtn = __compDateStr;

                return _rtn;
            }
            set { Set(() => CompDateStr, ref __compDateStr, value); }
        }

        private string __compShiftStr = "";

        public string CompShiftStr {
            get { return string.IsNullOrEmpty(__compShiftStr) ? (Lang.global_txtNumber + (LoginInfo.wInputShift ?? "") + Lang.global_txtShift) : __compShiftStr; }
            set { Set(() => CompShiftStr, ref __compShiftStr, value); }
        }

        public LinearGradientBrush DB_Connect_Color {
            get {
                switch (__DB_Connect) {
                    case "V2":
                        return Application.Current.FindResource("Brush_Global_ButtonV2") as LinearGradientBrush;
                    case "UAT":
                        return Application.Current.FindResource("Brush_Global_ButtonUAT") as LinearGradientBrush;
                    case "LiveDowntime":
                        return Application.Current.FindResource("Brush_Global_ButtonLiveDownTime") as LinearGradientBrush;
                    default:
                        return Application.Current.FindResource("Brush_Global_Button") as LinearGradientBrush;
                };
            }
        }

        public bool IsEnabledIVRAPPSIP {
            get {
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_IVR_APPSIP", "") == "Y") {
                    return true;
                }
                else {
                    return false;
                }
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = "";
            ModuleTitle = "CORE";
        }

        public void CallAppUpdate() {
            string downloadGroupName = "";
            UpdateCheckInfo info = null;
            if (ApplicationDeployment.IsNetworkDeployed) {
                ApplicationDeployment deploy = ApplicationDeployment.CurrentDeployment;
                try {
                    // Get detailed information.
                    info = deploy.CheckForDetailedUpdate();
                }
                catch (DeploymentDownloadException dde) {
                    MessageBox.Show("The new version of the application cannot be downloaded at this time. \n\nPlease check your network connection, or try again later. Error: " + dde.Message);
                    return;
                }
                catch (InvalidDeploymentException ide) {
                    MessageBox.Show("Cannot check for a new version of the application. The ClickOnce deployment is corrupt. Please redeploy the application and try again. Error: " + ide.Message);
                    return;
                }
                catch (InvalidOperationException ioe) {
                    MessageBox.Show("This application cannot be updated. It is likely not a ClickOnce application. Error: " + ioe.Message);
                    return;
                }

                //Boolean doUpdate = true;
                /*
                if (!deploy.IsFileGroupDownloaded(downloadGroupName)) {
                    MessageBoxResult dialogResult = MessageBox.Show("還沒有存在 download group 的文件，是否下載?", "Update Available", MessageBoxButton.OKCancel);
                    if (MessageBoxResult.OK == dialogResult) {
                        deploy.DownloadFileGroup(downloadGroupName);
                    }
                }
                else {
                    MessageBoxResult dialogResult = MessageBox.Show("已經存在 download group 的文件，是否執行 download group?", "Update Available", MessageBoxButton.OKCancel);
                    if (MessageBoxResult.OK == dialogResult) {
                        deploy.DownloadFileGroup(downloadGroupName);
                    }
                }
                */

                if (info.UpdateAvailable) {
                    try {
                        // Check if update is required. If not, ask user if they actually want to install.
                        if (!info.IsUpdateRequired) {
                            MessageBoxResult dialogResult = MessageBox.Show("An update is available. Would you like to update the application now?", "Update Available", MessageBoxButton.OKCancel);
                            if ((MessageBoxResult.OK == dialogResult)) {
                                deploy.Update();
                                //close and update
                                MessageBox.Show("The application has been upgraded, and will now restart.");
                                System.Windows.Forms.Application.Restart();
                                Application.Current.Shutdown();
                            }
                        }
                        /*
                        if (!deploy.IsFileGroupDownloaded(downloadGroupName)) {
                            MessageBoxResult dialogResult = MessageBox.Show("還沒有存在 download group 的文件，是否下載?", "Update Available", MessageBoxButton.OKCancel);
                            if (MessageBoxResult.OK == dialogResult) {
                                deploy.DownloadFileGroup(downloadGroupName);
                            }
                        }
                        else {
                            MessageBoxResult dialogResult = MessageBox.Show("已經存在 download group 的文件，是否執行 download group?", "Update Available", MessageBoxButton.OKCancel);
                            if (MessageBoxResult.OK == dialogResult) {
                                deploy.DownloadFileGroup(downloadGroupName);
                            }
                        }
                         * */
                    }
                    catch (DeploymentDownloadException dde) {
                        MessageBox.Show("Cannot install the latest version of the application. \n\nPlease check your network connection, or try again later. Error: " + dde);
                        return;
                    }
                    catch (DeploymentException) {
                        MessageBox.Show("Downloading file group failed. Group name: " + downloadGroupName + "; DLL name: ");
                        throw;
                    }
                }
            }
        }

        public NotifyMessageViewModel NotifyMessage {
            get {
                if (!SimpleIoc.Default.IsRegistered<NotifyMessageViewModel>()) {
                    SimpleIoc.Default.Register<NotifyMessageViewModel>();
                }
                return ServiceLocator.Current.GetInstance<NotifyMessageViewModel>();
            }
        }

        public CountDownViewModel CountDownMessage {
            get {
                if (!SimpleIoc.Default.IsRegistered<CountDownViewModel>()) {
                    SimpleIoc.Default.Register<CountDownViewModel>();
                }
                return ServiceLocator.Current.GetInstance<CountDownViewModel>();
            }
        }

        public void Dispose() {
            Dispose(true);
            GC.SuppressFinalize(this);
        }

        public override void Cleanup() {
            if (!SysInfo.IsCloseAndReLogin) {
                Func.SendCloseMonitor();
            }

            if (__UcAgentCdVMCardReader != null) {
                __UcAgentCdVMCardReader.Cleanup();
            }

            if (__signalRHubService != null) {
                __signalRHubService.UnRegisterListener();
            }

            Variable.StaticPropertyChanged -= Variable_GlobalPropertyChanged;
            SimpleIoc.Default.Unregister<MainViewModel>();
            Messenger.Default.Unregister(this);
            Func.CleanServer();
            UnsubscribeInputHook();
            //__watcher.Changed -= new FileSystemEventHandler(watcher_Changed);
            //StartListenQRNamedPipeServerStream();
            if (__isQREnabled) {
                __listener.UnRegisterChannel("RollsMaryQR");
                __listener.UnRegisterChannel("RollsMaryQR_APPS");
            }

            base.Cleanup();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "CHANGECOMP" && pRtnType == PopupResultType.Success) {
                if (pRtn.bData is Visibility) {
                    ShowTelbDet = (Visibility)pRtn.bData == Visibility.Visible ? true : false;
                    ShowSCMv3Telebet = (Visibility)pRtn.bData == Visibility.Visible ? true : false;
                    ShowBtnTelbV2 = (Visibility)pRtn.bData == Visibility.Visible ? true : false;
                    ShowPokerTranCentre = IsPokerComp();
                    ShowHoldChipTran = IsHoldChipTranComp();
                }
                if (LoginInfo.wCompMainNo == LoginInfo.wCompNo && LoginInfo.wCageMainCodeIn == LoginInfo.wCageCodeIn)
                    CompNameStr = LoginInfo.wCageCName;
                else
                    CompNameStr = LoginInfo.wCageMainShortName + " -> " + LoginInfo.wCageShortName;
                //CompNameStr = LoginInfo.wCompCName;
                CompCurrencyStr = LoginInfo.wCurrCode;
                CompDateStr = (((DateTime)LoginInfo.wInputDate).ToString(ConstantString.STR_DATE));
                CompShiftStr = (Lang.global_txtNumber + (LoginInfo.wInputShift ?? "") + Lang.global_txtShift);
                //轉場之後check圖片
                GetMonitorPhoto(true);

                CurrentView = null;
                NavigationBarViewModel = new NavigationBarViewModel();
                NavigateHistoryViewModel.ClearHistory();
                AgentNavigateHistoryViewModel.ClearHistory();

                __signalRHubService.UnRegisterListener();
                __signalRHubService.RegisterListener();

                GetCashTransferRefundCount();
                GetUnCompletedApprovedAgentApplicationCount();
                GetPitRequestCount();
                GetCFAPPRequestCount();
                GetIRAPPRequestCount();
                GetRemittanceTranExchangeCount();
                GetCustomerCountTelebetTran();
                GetTelebetTranFundInRequestCount();
                GetTelebetTranListCount();
                GetTelebetV2TranCount();
                GetCustExtRollRequestCount();
                GetDeptNotificationCount();
                GetDeviceList();
                GetPokerTranCentreCount();
                GetHoldChipTranCount();
            }

            if (pRtnType == PopupResultType.Success && pRtn.bFunctionCd == "PITQRCODE") {
                qrCodeUpdateUserRid = pRtn.bRowID;
            }
        }

        #endregion public functions

        #region private functions

        private void RegisterMessages() {
            Messenger.Default.Register<FunctionMessage>(this, OnFunctionMessage);
            Messenger.Default.Register<ShiftCutMessage>(this, OnShiftCutMessage);
            Messenger.Default.Register<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
            Messenger.Default.Register<CiscoDataMessage>(this, OnCiscoDataMessage);
            Messenger.Default.Register<CiscoStatusMessage>(this, OnCiscoStatusMessage);
            Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<UpdateTelebetCountMessage>(this, OnUpdateTelebetCountMessage);
            Messenger.Default.Register<UpdateTelebetTranFundInRequestCountMessage>(this, OnUpdateTelebetTranFundInRequestCountMessage);
            Messenger.Default.Register<UpdateTelebetTranListCountMessage>(this, OnUpdateTelebetTranListCountMessage);
            Messenger.Default.Register<UpdateTelebetV2CountMessage>(this, OnUpdateTelebetV2CountMessage);
            Messenger.Default.Register<ProfileReturnMessage>(this, OnProFileMessage);
            Messenger.Default.Register<TypeKeyTaskMessage>(this, OnTypeKeyTaskMessage);
            Messenger.Default.Register<AgentNavigateHistoryRefreshMessage>(this, OnAgentNavigateHistoryRefreshMessage);
            Messenger.Default.Register<SelectAgentNavigateHistoryMessage>(this, OnSelectAgentNavigateHistoryMessage);
            Messenger.Default.Register<SelectNavigateHistoryMessage>(this, OnSelectNavigateHistoryMessage);
            Messenger.Default.Register<UpdateVersionMessage>(this, OnVersionUpdateMessage);
            Messenger.Default.Register<QNDataMessage>(this, OnQNDataMessage);
            Messenger.Default.Register<SignalRMessage>(this, OnSignalRMessage);
            Messenger.Default.Register<UpdateCurrencyPeriodMessage>(this, OnUpdateCurrencyPeriodMessage);
            Messenger.Default.Register<UpdateFunctionMessage>(this, OnUpdateFunctionMessage);
            Messenger.Default.Register<UpdateSysTableMessage>(this, OnUpdateSysTableMessage);
            Messenger.Default.Register<UpdateUserSettingsMessage>(this, OnUpdateUserSettingsMessage);
            Messenger.Default.Register<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);
            Messenger.Default.Register<UpdateCustExtRollRequestMessage>(this, OnUpdateCustExtRollRequestMessage);
            Messenger.Default.Register<UpdateDeptNotificationMessage>(this, OnUpdateDeptNotificationMessage);
            Messenger.Default.Register<RemoveDynamicTypeMessage>(this, OnRemoveDynamicType);

            Messenger.Default.Register<MessengerAction>(this, OnNavigateLastViewMessage);
            Messenger.Default.Register<UpdateCashTransferRefundCountMessage>(this, OnUpdateGetCashTransferRefundCountMessage);
            Messenger.Default.Register<UpdateAgentApplicationCountMessage>(this, OnUpdateAgentApplicationCountMessage);
            Messenger.Default.Register<UpdatePitRequestCountMessage>(this, OnUpdatePitRequestCountMessage);
            Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCFAgentApplicationCountMessage);
            Messenger.Default.Register<UpdateIRApplTokenCountMessage>(this, OnUpdateIRAgentApplicationCountMessage);
            Messenger.Default.Register<UpdateRemittanceTranExchangeCountMessage>(this, OnUpdateRemittanceTranExchangeCountMessage);

            // 需求訂務
            Messenger.Default.Register<UpdateReqBookingQtyMessage>(this, OnUpdateReqBookingQtyMessage);
            // slow down
            Messenger.Default.Register<ProcessTokenMessage>(this, OnCheckTokenExpireMessage);
        }

        /// <summary>
        /// 返回上一次打開的頁面，用于進入頁面沒有權限后的返回. e.g.LoginInfo.wNotForRolling == "Y"
        /// </summary>>
        private void OnNavigateLastViewMessage(MessengerAction pMessage) {
            if (pMessage != MessengerAction.RETURN_LASTVIEW) {
                return;
            }
            if (__navigateHistoryViewModel.NavigateHistoryList != null && __navigateHistoryViewModel.NavigateHistoryList.Count > 1) {
                int _count = __navigateHistoryViewModel.NavigateHistoryList.Count;
                NavigateHistory _nc = __navigateHistoryViewModel.NavigateHistoryList[_count - 1];
                _nc.LastActiveTime = DateTime.Now;

                NavigateHistoryViewModel _nhvm = _nc.View.DataContext as NavigateHistoryViewModel;
                CurrentView = (BaseCore)(_nc.View);

                if (CurrentView != null) {
                    ViewModelBase _currentVM = (ViewModelBase)CurrentView.DataContext;
                    if (_currentVM != null)
                        __navigationBarViewModel.NavigationItemDataList = new ObservableCollection<NavigationItemModel>(_currentVM.NavigationItemList);
                }

                //移除當前那個頁面
                NavigateHistory _nh = __navigateHistoryViewModel.NavigateHistoryList[_count - 2];
                __navigateHistoryViewModel.RemoveCurrentHistory(_nh);
                ShowMessage(DialogType.Error, Lang.msgNotAllowToUseThisFunction);
            }
            else if (__navigateHistoryViewModel.NavigateHistoryList != null && __navigateHistoryViewModel.NavigateHistoryList.Count == 1) {
                NavigateHistory _nh = __navigateHistoryViewModel.NavigateHistoryList[0];
                __navigateHistoryViewModel.RemoveCurrentHistory(_nh);
                CurrentView = null;
                ShowMessage(DialogType.Error, Lang.msgNotAllowToUseThisFunction);
            }
        }

        private void OnTypeKeyTaskMessage(TypeKeyTaskMessage pMessage) {
            if (string.IsNullOrEmpty(pMessage.pTypeKey))
                return;

            if (!Variable.TypeKeyIsTaskInProgressDict.ContainsKey(pMessage.pTypeKey))
                return;

            if (!string.IsNullOrEmpty(pMessage.pTaskKey) && !Variable.TypeKeyIsTaskInProgressDict[pMessage.pTypeKey].Where(w => w.TaskKey == pMessage.pTaskKey).Any())
                return;

            TypeKeyTaskModel _tkt = null;

            if (string.IsNullOrEmpty(pMessage.pTaskKey))
                _tkt = Variable.TypeKeyIsTaskInProgressDict[pMessage.pTypeKey].FirstOrDefault();
            else
                _tkt = Variable.TypeKeyIsTaskInProgressDict[pMessage.pTypeKey].Where(w => w.TaskKey == pMessage.pTaskKey).FirstOrDefault();

            if (_tkt == null)
                return;

            App.Current.Dispatcher.Invoke(() => {
                BaseCore _view = null;

                if (!string.IsNullOrEmpty(_tkt.TargetPageNamespace) && !string.IsNullOrEmpty(_tkt.TargetPageLibraryName)) {
                    _view = CreateUserControlFromAssembly(_tkt.TargetPageNamespace, _tkt.TargetPageLibraryName, _tkt.ViewInstanceKey);
                }
                else {
                    NavigateHistoryViewModel.NavigateHistoryList.ToList().ForEach(fe => {
                        if (fe.View.DataContext as ViewModelBase != null) {
                            if ((fe.View.DataContext as ViewModelBase).TypeKey == pMessage.pTypeKey) {
                                _view = fe.View;
                            }
                        }
                    });
                }

                if (_view == null)
                    return;

                if (_tkt.IsTargetPopup) {
                    if (_view != null) {
                        ViewModelBase _viewModel = (ViewModelBase)_view.DataContext;
                        if (_viewModel != null) {
                            Variable.CurrentPopupContentTypeKey = _viewModel.TypeKey;
                            _viewModel.IsPopup = true;
                            _viewModel.ParamIn = _tkt.TargetPageParam;
                            _viewModel.LibraryName = _tkt.OriPageLibraryName;
                            _viewModel.ClassNamespace = _tkt.OriPageNamespace;
                        }

                        PopupBaseWindowView_Manual _Popup = new PopupBaseWindowView_Manual();
                        Messenger.Default.Send(new PopupBindingMessage() {
                            pView = _view,
                            pWindow = _Popup,
                            IsPopupButton = true,
                            pParam = _tkt.TargetPageParam
                        });
                        try {
                            _Popup.Owner = Application.Current.Windows[Application.Current.Windows.Count - 2];
                        }
                        catch {
                            _Popup.Owner = Application.Current.Windows[0];

                        }


                        _viewModel.Preload();
                        UpdateValuesWithViewModelData(_view);

                        if (_Popup.ShowDialog() == true) {
                            Messenger.Default.Send(new PopupReturnMessage() {
                                pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                pResultModel = ((ViewModelBase)_view.DataContext).ParamOut,
                                pResult = PopupResultType.Success
                            }, _tkt.TargetRtnToken);
                        }
                        else {
                            Messenger.Default.Send(new PopupReturnMessage() {
                                pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                pResult = PopupResultType.Cancel,
                            }, _tkt.TargetRtnToken);
                        }
                    }
                }
                else {
                    try {
                        ViewModelBase _previousVM = null;

                        if (CurrentView != null)
                            _previousVM = (ViewModelBase)CurrentView.DataContext;

                        //Navigation Bar
                        List<NavigationItemModel> _nimList = new List<NavigationItemModel>();

                        //Navigation History
                        string _key = null;

                        if (!string.IsNullOrEmpty(_tkt.TargetViewKey))
                            _key = _tkt.TargetViewKey;

                        List<NavigationItemModel> _currNimList = ProcessNavigationHistory(_view, _nimList, _tkt.TargetPageNamespace, _tkt.TargetPageLibraryName, _tkt.TargetActionType, _key, _tkt.TargetPageParam);

                        if (CurrentView == null) {
                            ShowMessage(DialogType.Information, "Invalid page," + _tkt.TargetPageNamespace);
                            return;
                        }

                        ViewModelBase _currentVM = (ViewModelBase)CurrentView.DataContext;
                        Variable.CurrentMainContentTypeKey = _currentVM.TypeKey;
                        _currentVM.ParamIn = _tkt.TargetPageParam;
                        _currentVM.PageActionType = _tkt.TargetActionType;

                        _currentVM.LibraryName = _tkt.OriPageLibraryName;
                        _currentVM.ClassNamespace = _tkt.OriPageNamespace;

                        _currentVM.Preload();
                        UpdateValuesWithViewModelData(CurrentView);

                        List<NavigationItemModel> _newNimList = ProcessNavigationBar(_currentVM, _currNimList);

                        __navigationBarViewModel.NavigationItemDataList = new ObservableCollection<NavigationItemModel>(_newNimList);

                        _currentVM.NavigationItemList = _newNimList;

                        //ReBindingView();
                    }
                    catch (Exception) {
                        //ReBindingView();
                    }
                }
            });
        }

        private void OnAgentNavigateHistoryRefreshMessage(AgentNavigateHistoryRefreshMessage pMessage) {
            //if (AgentNavigateHistoryViewModel != null && AgentNavigateHistoryViewModel.AgentNavigateHistoryList != null) {
            // AgentNavigateHistory _anh = AgentNavigateHistoryViewModel.AgentNavigateHistoryList.Where(w => w.pAgentCode == pMessage.pAgentCode).FirstOrDefault();
            foreach (AgentNavigateHistory _anh in AgentNavigateHistoryViewModel.AgentNavigateHistoryList) {
                if (_anh != null && _anh.View != null) {
                    if (_anh.View != null && _anh.View.DataContext as ViewModelBase != null) {
                        Type myType = _anh.View.DataContext.GetType();

                        IList<PropertyInfo> _props = new List<PropertyInfo>(myType.GetProperties());

                        foreach (PropertyInfo _prop in _props) {
                            if (_prop.Name == "AgentSummaryData" || _prop.Name == "AgentSummaryViewModel") {
                                object _asData = new object();

                                if (_prop.Name == "AgentSummaryData") {
                                    _asData = _prop.GetValue(_anh.View.DataContext, null);
                                }
                                else if (_prop.Name == "AgentSummaryViewModel") {
                                    _asData = _prop.GetValue(_anh.View.DataContext, null).GetType().GetProperties().Where(q => q.Name == "AgentSummaryData").First().GetValue(_prop.GetValue(_anh.View.DataContext, null), null);
                                }

                                if (_asData != null) {
                                    Type _dataType = _asData.GetType();
                                    IList<PropertyInfo> _asProps = new List<PropertyInfo>(_dataType.GetProperties());
                                    foreach (PropertyInfo _asProp in _asProps) {
                                        if (_asProp.Name == "wAgentCode_Display") {
                                            object _displayVal = _asProp.GetValue(_asData, null);
                                            _anh.AgentCodeDisplay = _displayVal != null ? _displayVal.ToString() : "";
                                        }
                                        else if (_asProp.Name == "wAgentCode_Src") {
                                            object _displayVal = _asProp.GetValue(_asData, null);
                                            _anh.AgentCodeSrc = _displayVal != null ? _displayVal.ToString() : "";
                                        }
                                        else if (_asProp.Name == "wAgentCode_Old") {
                                            object _displayVal = _asProp.GetValue(_asData, null);
                                            _anh.AgentCodeOld = _displayVal != null ? _displayVal.ToString() : "";
                                        }
                                        else if (_asProp.Name == "wCName") {
                                            object _displayVal = _asProp.GetValue(_asData, null);
                                            _anh.AgentName = _displayVal != null ? _displayVal.ToString() : "";
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                //}
            }
        }

        private void OnProFileMessage(ProfileReturnMessage pMessage) {
            if (pMessage.pMessage == "CloseMainWindow") {
                OnExitCommand();
            }
        }

        private void OnShiftCutMessage(ShiftCutMessage pMessage) {
            //if (pMessage.IsLocalChange) {
            //    __signalRHubService.ChangeShift(LoginInfo.wCompMainNo.ToString(), pMessage.CurrentCompDate, pMessage.CurrentCompShift);
            //}

            CoreSysInfoService _CoreSysInfoService = new CoreSysInfoService();
            _CoreSysInfoService.GetCompShift_ByCompNo();

            CompShiftStr = Lang.global_txtNumber + pMessage.CurrentCompShift.ToString() + Lang.global_txtShift;
            CompDateStr = pMessage.CurrentCompDate == null ? "" : ((DateTime)pMessage.CurrentCompDate).ToString(ConstantString.STR_DATE);
        }

        private void OnPlaceShiftCutMessage(PlaceShiftCutMessage pMessage) {
            LoginInfo.wPlaceDate = pMessage.CurrentCompDate;
            //if (pMessage.IsLocalChange)
            //    __signalRHubService.PlaceChangeShift(LoginInfo.wCompMainNo.ToString(), pMessage.CurrentCompDate);
        }

        private void OnCiscoDataMessage(CiscoDataMessage pMessage) {
            if (pMessage == null || string.IsNullOrEmpty(pMessage.TelNo) || pMessage.IsHandled)
                return;

            pMessage.IsHandled = true;

            if (!pMessage.IsChangingAgent) {
                if (pMessage.CiscoType == ENUM_CISCO_TYPE.CALL_IN)
                    SysInfo.CiscoIn = new CiscoModel() { Guid = pMessage.Guid, TelExt = LoginInfo.TelExt, Status = "1200", StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.global_txtSuccess + Lang.txtConnected + "(1200)" + "\r\n" };
                else if (pMessage.CiscoType == ENUM_CISCO_TYPE.CALL_OUT)
                    SysInfo.CiscoOut = new CiscoModel() { Guid = pMessage.Guid, TelExt = LoginInfo.TelExt, Status = "1200", StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.global_txtSuccess + Lang.txtConnected + "(1200)" + "\r\n" };
            }

            string _countryCode = pMessage.CountryCode;
            string _telNo = pMessage.TelNo;

            bool _isSIPNumber = false; //OP#21393,加入網絡撥號功能及APPS狀態
            string _countryCode_AppSIP = string.Empty;
            string _telNo_AppSIP = string.Empty;
            string _appCode = string.Empty;

            if (string.IsNullOrEmpty(_countryCode)) {
                string[] _telArr = pMessage.TelNo.Replace("+", "").Split('-');

                if (_telArr.Length != 2)
                    return;

                _countryCode = _telArr[0];
                _telNo = _telArr[1];

                //OP#21393, 加入網絡撥號功能及APPS 狀態, 傳進來的是SIPNumber,要去dbo.mAppSIP拿tel
                if (IsEnabledIVRAPPSIP) {
                    if (string.IsNullOrEmpty(_countryCode) && !string.IsNullOrEmpty(_telNo)) {
                        GetAppSIPTelInfoBySIPNumberRp _appSIPRp = __repository.GetAppSIPTelInfoBySIPNumber(new GetAppSIPTelInfoBySIPNumberRt() { pSIPNumber = _telNo });
                        if (_appSIPRp != null && _appSIPRp.msg == "OK") {
                            if (_appSIPRp != null && _appSIPRp.wLst != null && _appSIPRp.wLst.Count() > 0) {
                                GetAppSIPTelInfoBySIPNumberResult _result = _appSIPRp.wLst.FirstOrDefault();
                                _countryCode_AppSIP = _result.wDialCode;
                                _telNo_AppSIP = _result.wTel;
                                _appCode = _result.wAppCode;
                                _isSIPNumber = true;
                            }
                        }
                        else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _appSIPRp.msg);
                        }

                    }
                }
            }

            if (pMessage.CiscoType == ENUM_CISCO_TYPE.CALL_IN) {
                SysInfo.CiscoIn.CountryCode = _countryCode;
                SysInfo.CiscoIn.TelNo = _telNo;
                if (IsEnabledIVRAPPSIP && _isSIPNumber) {
                    SysInfo.CiscoIn.IsAppSIP = true;
                }
            }
            else if (pMessage.CiscoType == ENUM_CISCO_TYPE.CALL_OUT) {
                SysInfo.CiscoOut.CountryCode = _countryCode;
                SysInfo.CiscoOut.TelNo = _telNo;
                if (IsEnabledIVRAPPSIP && _isSIPNumber) {
                    SysInfo.CiscoOut.IsAppSIP = true;
                }
            }

            if (IsCiscoCallActive() && !__isPollingCiscoStatusActive)
                StartPollingCiscoStatus();

            Messenger.Default.Send(new CiscoDataMessage { IsHandled = true });

            GetAgentByTelNoRp _rp = __repository.GetAgentByTelNo(new GetAgentByTelNoRt() { pTelNo = _telNo, pCountryCode = _countryCode });

            if (_rp != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                //Close current popup                
                CiscoBarVM.TelExtDisplayStr = "";
                _rp.wLst.ToList().ForEach(fe => fe.wCiscoType = pMessage.CiscoType);

                if (pMessage.IsChangingAgent) {
                    CreatePopup(typeof(TelExtView), "", new ModelBase() { bData = _rp.wLst.ToList() }, true);
                }
                else {
                    string _agentListStr = "";

                    //_rp.wLst.ToList().ForEach(e => _agentListStr += "\r\n" + e.wAgentCode_Display + "(" + e.wCName + ")");
                    CiscoBarVM.TelExtAgentList = _rp.wLst.ToList();
                    CiscoBarVM.TelExtDisplayStr = "(" + _rp.wLst.Count().ToString() + ")";
                    if (_isSIPNumber) {
                        CiscoBarVM.TelListStr = Lang.txtReceive + _appCode + Lang.global_msgCiscoAppSIPAgent + "(" + (!string.IsNullOrEmpty(_countryCode_AppSIP) ? ("+" + _countryCode_AppSIP + "-") : "") + _telNo_AppSIP + ")\r\n" + _agentListStr;
                    }
                    else {
                        CiscoBarVM.TelListStr = Lang.global_msgCiscoAgent + "(" + (pMessage.TelNo.Contains("-") ? "+" : "") + pMessage.TelNo + ")\r\n" + _agentListStr;
                    }

                    CiscoBarVM.OriCiscoDataMessage = pMessage;

                    Messenger.Default.Send(new FunctionMessage {
                        pViewType = typeof(CiscoBarMessageView),
                        pRtnToken = "",
                        pParam = new ModelBase() { bData = CiscoBarVM },
                        pAuthorized = Authorized,
                        pParentTypeKey = "",
                        pCallMethod = CallMethod.Popup,
                        IsPopupButton = false,
                        pActionType = ActionType.NONE,
                        IsPopupAutoLocation = true
                    });
                }
            }
            else {
                ShowMessage(DialogType.Error, Lang.global_txtNotFound + Lang.txtTelExtAgent + "(" + (pMessage.TelNo.Contains("-") && pMessage.TelNo[0] != '-' ? "+" : "") + pMessage.TelNo + ")", 12);

                CiscoBarVM.TelExtAgentList = new List<GetAgentByTelNoResult>();
                CiscoBarVM.TelExtDisplayStr = "";
            }
        }

        private void OnCiscoStatusMessage(CiscoStatusMessage pMessage) {
            if (!pMessage.IsHandled)
                return;

            if (pMessage.IsStatusMonitor && IsCiscoCallActive() && !__isPollingCiscoStatusActive) {
                StartPollingCiscoStatus();
                return;
            }

            if ((SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid && pMessage.StatusDateTime <= SysInfo.CiscoIn.LatestUpdateStatusTime)
                || (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid && pMessage.StatusDateTime <= SysInfo.CiscoOut.LatestUpdateStatusTime)) {

                if (IsCiscoCallActive() && !__isPollingCiscoStatusActive)
                    StartPollingCiscoStatus();

                return;
            }

            string _prevStatus = "";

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
                        _prevStatus = SysInfo.CiscoIn.Status;
                        SysInfo.CiscoIn.Status = pMessage.Status;
                    }
                    else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoIn.Status;
                        SysInfo.CiscoIn.Status = "1200";    //已接通客戶
                    }
                    else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoIn.Status;
                        SysInfo.CiscoIn.Status = "1200";    //已接通客戶
                    }
                    else if (pMessage.Status == "0007") {   //戶主認証密碼修改成功
                        _prevStatus = SysInfo.CiscoIn.Status;
                        SysInfo.CiscoIn.Status = "1200";   //已接通客戶
                    }
                    else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        _prevStatus = SysInfo.CiscoIn.Status;
                        SysInfo.CiscoIn.Status = "1200";    //已接通客戶
                    }
                    else {
                        SysInfo.CiscoIn = null;
                    }

                    if (SysInfo.CiscoIn != null)
                        SysInfo.CiscoIn.LatestUpdateStatusTime = pMessage.StatusDateTime;
                }

                //if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.CountryCode) && !string.IsNullOrEmpty(SysInfo.CiscoIn.TelNo) && (_prevStatus != SysInfo.CiscoIn.Status || pMessage.Status == "1200")) {//OP#21393,加入網絡撥號功能及APPS狀態
                if (SysInfo.CiscoIn != null && (!string.IsNullOrEmpty(SysInfo.CiscoIn.CountryCode) || IsEnabledIVRAPPSIP) && !string.IsNullOrEmpty(SysInfo.CiscoIn.TelNo) && (_prevStatus != SysInfo.CiscoIn.Status || pMessage.Status == "1200")) {
                    string _telNo = SysInfo.CiscoIn.TelNo;
                    if (_telNo.Contains("-"))
                        _telNo = _telNo.Substring(_telNo.IndexOf('-'), _telNo.Length - _telNo.IndexOf('-')).Replace("-", "");

                    GetAgentByTelNoRp _rp = __repository.GetAgentByTelNo(new GetAgentByTelNoRt() { pTelNo = _telNo, pCountryCode = SysInfo.CiscoIn.CountryCode });

                    if (_rp != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                        SysInfo.CiscoIn.TelAgentList = _rp.wLst.Select(s => new TelAgentModel() { AgentCodeIn = s.wAgentCodeIn, CountryCode = SysInfo.CiscoIn.CountryCode, TelNo = _telNo }).ToList();
                    }
                    else {
                        SysInfo.CiscoIn.TelAgentList = new List<TelAgentModel>();
                    }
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
                        _prevStatus = SysInfo.CiscoOut.Status;
                        SysInfo.CiscoOut.Status = pMessage.Status;
                    }
                    else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoOut.Status;
                        SysInfo.CiscoOut.Status = "1200";   //已接通客戶                        
                    }
                    else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoOut.Status;
                        SysInfo.CiscoOut.Status = "1200";    //已接通客戶                        
                    }
                    else if (pMessage.Status == "0007") {   //戶主認証密碼修改成功
                        _prevStatus = SysInfo.CiscoOut.Status;
                        SysInfo.CiscoOut.Status = "1200";   //已接通客戶
                    }
                    else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        _prevStatus = SysInfo.CiscoOut.Status;
                        SysInfo.CiscoOut.Status = "1200";    //已接通客戶                        
                    }
                    else {
                        SysInfo.CiscoOut = null;
                    }

                    if (SysInfo.CiscoOut != null)
                        SysInfo.CiscoOut.LatestUpdateStatusTime = pMessage.StatusDateTime;

                    //if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.CountryCode) && !string.IsNullOrEmpty(SysInfo.CiscoOut.TelNo) && (_prevStatus != SysInfo.CiscoOut.Status || pMessage.Status == "1200")) {//OP#21393,加入網絡撥號功能及APPS狀態
                    if (SysInfo.CiscoOut != null && (!string.IsNullOrEmpty(SysInfo.CiscoOut.CountryCode) || IsEnabledIVRAPPSIP) && !string.IsNullOrEmpty(SysInfo.CiscoOut.TelNo) && (_prevStatus != SysInfo.CiscoOut.Status || pMessage.Status == "1200")) {
                        string _telNo = SysInfo.CiscoOut.TelNo;
                        if (_telNo.Contains("-"))
                            _telNo = _telNo.Substring(_telNo.IndexOf('-'), _telNo.Length - _telNo.IndexOf('-')).Replace("-", "");

                        GetAgentByTelNoRp _rp = __repository.GetAgentByTelNo(new GetAgentByTelNoRt() { pTelNo = _telNo, pCountryCode = SysInfo.CiscoOut.CountryCode });

                        if (_rp != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                            SysInfo.CiscoOut.TelAgentList = _rp.wLst.Select(s => new TelAgentModel() { AgentCodeIn = s.wAgentCodeIn, CountryCode = SysInfo.CiscoOut.CountryCode, TelNo = _telNo }).ToList();
                        }
                        else {
                            SysInfo.CiscoOut.TelAgentList = new List<TelAgentModel>();
                        }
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
                        _prevStatus = SysInfo.CiscoAppIVR.Status;
                        SysInfo.CiscoAppIVR.Status = pMessage.Status;
                    }
                    else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoAppIVR.Status;
                        //SysInfo.CiscoAppIVR.Status = "1200";   //已接通客戶                        
                        SysInfo.CiscoAppIVR = null;
                    }
                    else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        if (SysInfo.CiscoIn.AgentCodeIn != null) {
                            SendChangedPwdSMS(SysInfo.CiscoIn.AgentCodeIn);
                        }
                        _prevStatus = SysInfo.CiscoAppIVR.Status;
                        //SysInfo.CiscoAppIVR.Status = "1200";    //已接通客戶  

                        if (SysInfo.CiscoAppIVR.IsPassReset) {
                            SysInfo.IVR = new IVRModel();
                            SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                            SysInfo.IVR.wAgentCodeIn = SysInfo.CiscoAppIVR.TargetAgentCodeIn;
                            SysInfo.IVR.wCheckAgentCodeIn = SysInfo.CiscoAppIVR.AgentCodeIn;
                            SysInfo.IVR.wIVRpw = pMessage.PIN;
                            SysInfo.IVR.wAgentCode_Display = SysInfo.CiscoAppIVR.AgentCode;
                        }

                        SysInfo.CiscoAppIVR = null;
                    }
                    else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                        _prevStatus = SysInfo.CiscoAppIVR.Status;
                        //SysInfo.CiscoAppIVR.Status = "1200";   //已接通客戶
                        SysInfo.IVR = new IVRModel();
                        SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
                        SysInfo.IVR.wAgentCodeIn = SysInfo.CiscoAppIVR.TargetAgentCodeIn;
                        SysInfo.IVR.wCheckAgentCodeIn = SysInfo.CiscoAppIVR.AgentCodeIn;
                        SysInfo.IVR.wIVRpw = SysInfo.CiscoAppIVR.AgentIVR;
                        SysInfo.IVR.wAgentCode_Display = SysInfo.CiscoAppIVR.AgentCode;
                        OnShowIVRCommand();
                        SysInfo.CiscoAppIVR = null;
                    }
                    else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        _prevStatus = SysInfo.CiscoAppIVR.Status;
                        SysInfo.CiscoAppIVR.Status = "1200";    //已接通客戶                        
                    }
                    else if (pMessage.Status == "1000") {
                        SysInfo.CiscoAppIVR = null;
                    }
                    else if (pMessage.Status == "9999") {
                        SysInfo.CiscoAppIVR = null;
                    }

                    if (SysInfo.CiscoAppIVR != null) {
                        if (SysInfo.CiscoAppIVR.LatestUpdateStatusTime == null || pMessage.StatusDateTime > SysInfo.CiscoAppIVR.LatestUpdateStatusTime)
                            SysInfo.CiscoAppIVR.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + (pMessage.Message ?? "") + "\r\n" + SysInfo.CiscoAppIVR.StatusHistory;

                        SysInfo.CiscoAppIVR.LatestUpdateStatusTime = pMessage.StatusDateTime;
                    }
                }
            }

            if (IsCiscoCallActive() && !__isPollingCiscoStatusActive)
                StartPollingCiscoStatus();
        }

        private bool __isPollingCiscoStatusActive = false;
        private Task __pollingCiscoStatusTask;

        private void StopPollingCiscoStatus() {
            __isPollingCiscoStatusActive = false;
            __pollingCiscoStatusTask = null;
        }

        private void StartPollingCiscoStatus() {
            if (__isPollingCiscoStatusActive)
                return;

            __isPollingCiscoStatusActive = true;
            __pollingCiscoStatusTask = null;

            __pollingCiscoStatusTask = Task.Run(async () => {
                try {
                    while (__isPollingCiscoStatusActive && IsCiscoCallActive()) {
                        try {
                            GetCiscoStatusRp _rslt = __repository.GetCiscoStatus(new GetCiscoStatusRt() {
                                pInGuid = SysInfo.CiscoIn != null ? SysInfo.CiscoIn.Guid : null,
                                pInDateTime = SysInfo.CiscoIn != null ? (DateTime?)SysInfo.CiscoIn.LatestUpdateStatusTime : null,
                                pOutGuid = SysInfo.CiscoOut != null ? SysInfo.CiscoOut.Guid : null,
                                pOutDateTime = SysInfo.CiscoOut != null ? (DateTime?)SysInfo.CiscoOut.LatestUpdateStatusTime : null,
                                pAppGuid = SysInfo.CiscoAppIVR != null ? SysInfo.CiscoAppIVR.Guid : null,
                                pAppDateTime = SysInfo.CiscoAppIVR != null ? (DateTime?)SysInfo.CiscoAppIVR.LatestUpdateStatusTime : null,
                            });

                            if (_rslt != null && _rslt.wLst != null) {
                                foreach (GetCiscoStatusByGuidResult _s in _rslt.wLst) {
                                    if ((SysInfo.CiscoIn != null && _s.wKey == SysInfo.CiscoIn.Guid && (SysInfo.CiscoIn.LatestUpdateStatusTime == null || _s.wUpdDt > SysInfo.CiscoIn.LatestUpdateStatusTime))
                                    || (SysInfo.CiscoOut != null && _s.wKey == SysInfo.CiscoOut.Guid && (SysInfo.CiscoOut.LatestUpdateStatusTime == null || _s.wUpdDt > SysInfo.CiscoOut.LatestUpdateStatusTime))
                                    || (SysInfo.CiscoAppIVR != null && _s.wKey == SysInfo.CiscoAppIVR.Guid && (SysInfo.CiscoAppIVR.LatestUpdateStatusTime == null || _s.wUpdDt > SysInfo.CiscoAppIVR.LatestUpdateStatusTime))) {
                                        string[] _valueArr = _s.wValue.Split('|');

                                        if (_valueArr.Length >= 1) {
                                            if (_valueArr.Length >= 7) {
                                                try {
                                                    DateTime _statusDateTime;
                                                    DateTime.TryParse(_valueArr[6], out _statusDateTime);

                                                    Messenger.Default.Send(new CiscoStatusMessage {
                                                        Guid = _valueArr[1],
                                                        TelExt = _valueArr[2],
                                                        Status = _valueArr[3],
                                                        PIN = _valueArr[4],
                                                        Message = _valueArr[5],
                                                        StatusDateTime = _statusDateTime,
                                                        IsHandled = false
                                                    });

                                                    Messenger.Default.Send(new CiscoStatusMessage {
                                                        Guid = _valueArr[1],
                                                        TelExt = _valueArr[2],
                                                        Status = _valueArr[3],
                                                        PIN = _valueArr[4],
                                                        Message = _valueArr[5],
                                                        StatusDateTime = _statusDateTime,
                                                        IsHandled = true
                                                    });
                                                }
                                                catch { }
                                            }
                                        }
                                    }

                                    NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
                                    NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
                                    _Log.Trace(string.Format("{0}, DateTime{1}", "$$$Cisco polling: " + _s.wValue, DateTime.Now));
                                }
                            }

                        }
                        catch (Exception ex) {
                            Console.WriteLine(ex.Message);
                        }

                        if (SysInfo.CiscoAppIVR != null) {
                            if (SysInfo.CiscoAppIVR.CreateTime != null
                               && (DateTime.Now - (DateTime)(SysInfo.CiscoAppIVR.CreateTime)).TotalSeconds > (5 * 60)
                            ) {
                                Messenger.Default.Send(new CiscoStatusMessage {
                                    Guid = SysInfo.CiscoAppIVR.Guid,
                                    TelExt = SysInfo.CiscoAppIVR.TelExt,
                                    Status = "1000",
                                    PIN = "",
                                    Message = "",
                                    StatusDateTime = DateTime.Now,
                                    IsHandled = false
                                });

                                SysInfo.CiscoAppIVR = null;

                                MessageBox.Show(Lang.txtAppIVR + Lang.txtTimeOut);
                            }
                        }

                        await Task.Delay(5000);
                    }
                }
                catch (Exception ex) {
                    Console.WriteLine(ex.Message);
                }
                finally {
                    __isPollingCiscoStatusActive = false;
                }
            });
        }

        private bool IsCiscoCallActive() {
            bool _rtn = false;

            if ((SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid))
                || (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid))
                || SysInfo.CiscoAppIVR != null && !string.IsNullOrEmpty(SysInfo.CiscoAppIVR.Guid)) {
                _rtn = true;
            }

            return _rtn;
        }

        private void OnUpdateCountMessage(UpdateCountMessage pMessage) {
            if (pMessage.Type == SignalRCode.RemoteOperation_PLACE) {
                RemoteRollingCnt = pMessage.Count;
            }
            else if (pMessage.Type == SignalRCode.CustExtRoll_OTHERS) {
                GetCustExtRollRequestCount();
            }
            else if (pMessage.Type == SignalRCode.NewDeptNotification) {
                GetDeptNotificationCount();
            }
            else if (pMessage.Type == SignalRCode.PokerTranCentre) {
                GetPokerTranCentreCount();
            }
            else if (pMessage.Type == SignalRCode.HoldChipTran) {
                GetHoldChipTranCount();
            }
        }

        //private void OnUpdatePitCountMessage(UpdateTelebetV2CountMessage pMessage) {
        //    GetPitRequestCount();
        //}

        private void OnUpdateTelebetCountMessage(UpdateTelebetCountMessage pMessage) {
            try {
                string _msg = "Computer Name: " + LoginInfo.wMachineName
                            + ", Login GUID: " + LoginInfo.wLoginGuid
                            + ", Login Main CompNo: " + LoginInfo.wCompMainNo
                            + ", Login CompNo: " + LoginInfo.wCompNo
                            + ", SignalRCode: " + pMessage.Type ?? "null";

                WriteApiLog_CoreRt _rt = new WriteApiLog_CoreRt {
                    pCompNo = LoginInfo.wCompNo,
                    pApiName = "Main_SignalR_UpdateTelebetCount",
                    pQueryStr = "",
                    pPostData = _msg,
                    pTranType = "",
                    pSrc = "",
                    pResponse = "",
                    pReferRID = 0,
                    pStatus = "C",
                    pActionDt = null,
                    pType = ""
                };
                WriteAPILog(_rt);
            }
            catch (Exception) {
            }
            GetCustomerCountTelebetTran();

        }

        private void OnUpdateTelebetTranFundInRequestCountMessage(UpdateTelebetTranFundInRequestCountMessage pMessage) {
            GetTelebetTranFundInRequestCount();

        }

        private void OnUpdateTelebetTranListCountMessage(UpdateTelebetTranListCountMessage pMessage) {
            GetTelebetTranListCount();

        }

        private void OnUpdateTelebetV2CountMessage(UpdateTelebetV2CountMessage pMessage) {
            GetTelebetV2TranCount();

        }


        private void OnUpdateGetCashTransferRefundCountMessage(UpdateCashTransferRefundCountMessage pMessage) {
            GetCashTransferRefundCount();
        }

        private void OnUpdateAgentApplicationCountMessage(UpdateAgentApplicationCountMessage pMessage) {
            GetUnCompletedApprovedAgentApplicationCount();
        }

        private void OnUpdatePitRequestCountMessage(UpdatePitRequestCountMessage pMessage) {
            GetPitRequestCount();
        }

        private void OnUpdateCFAgentApplicationCountMessage(UpdateCountMessage pMessage) {
            GetCFAPPRequestCount();
        }

        private void OnUpdateIRAgentApplicationCountMessage(UpdateIRApplTokenCountMessage pMessage) {
            GetIRAPPRequestCount();
        }

        private void OnUpdateRemittanceTranExchangeCountMessage(UpdateRemittanceTranExchangeCountMessage pMessage) {
            GetRemittanceTranExchangeCount();
        }


        private async void WriteAPILog(WriteApiLog_CoreRt pRt) {
            await __repository.WriteApiLog_Core(pRt);
        }

        private void OnFunctionMessage(FunctionMessage pMessage) {
            App.Current.Dispatcher.Invoke(() => {
                BaseCore _view = null;

                switch (pMessage.pCallMethod) {
                    case CallMethod.Page:

                        #region Current View

                        ViewModelBase _currentVM = null;

                        try {
                            //Navigation Bar
                            List<NavigationItemModel> _nimList = new List<NavigationItemModel>();

                            //Navigation History
                            string _key = null;

                            if (pMessage.pPassBackKey is string)
                                if (!string.IsNullOrEmpty(pMessage.pPassBackKey as string))
                                    _key = pMessage.pPassBackKey as string;

                            List<NavigationItemModel> _currNimList = ProcessNavigationHistory(null, _nimList, pMessage.pNamespace, pMessage.pLibraryName, pMessage.pActionType, _key, pMessage.pParam);

                            if (CurrentView == null) {
                                ShowMessage(DialogType.Information, "Invalid page," + pMessage.pNamespace);
                                return;
                            }

                            _currentVM = (ViewModelBase)CurrentView.DataContext;
                            Variable.CurrentMainContentTypeKey = _currentVM.TypeKey;
                            _currentVM.MenuFunctionCd = pMessage.pMenuFunctionCd;
                            _currentVM.LibraryName = pMessage.pLibraryName;
                            _currentVM.ClassNamespace = pMessage.pNamespace;
                            _currentVM.ParentTypeKey = pMessage.pParentTypeKey;
                            _currentVM.ParamIn = pMessage.pParam;
                            _currentVM.PageActionType = pMessage.pActionType;

                            _currentVM.Preload();
                            UpdateValuesWithViewModelData(CurrentView);

                            // Return when Navigation
                            if (pMessage.pReturnMsg != null) {
                                _currentVM.OnChild_Closed(pMessage.pReturnMsg.pFunctionCd, pMessage.pReturnMsg.pResult, pMessage.pReturnMsg.pResultModel);
                            }

                            List<NavigationItemModel> _newNimList = ProcessNavigationBar(_currentVM, _currNimList);

                            __navigationBarViewModel.NavigationItemDataList = new ObservableCollection<NavigationItemModel>(_newNimList);

                            _currentVM.NavigationItemList = _newNimList;
                        }
                        catch (Exception _ex) {
                            ShowMessage(DialogType.Error, _currentVM != null ? _currentVM.FunctionCd : (Lang.global_txtNotFound + Lang.global_txtPage));
                        }

                        #endregion Current View

                        break;

                    case CallMethod.Popup:

                        #region PopUp

                        if (pMessage.pViewType != null)
                            _view = CreateUserControlFromAssembly(pMessage.pViewType.FullName, pMessage.pViewType.Module.Name, null, true);
                        else
                            _view = CreateUserControlFromAssembly(pMessage.pNamespace, pMessage.pLibraryName, null, true);

                        string _itemKey = "";

                        if (pMessage.pActionType.HasFlag(ActionType.EDIT)
                            || pMessage.pActionType.HasFlag(ActionType.INSERT)
                            || pMessage.pActionType.HasFlag(ActionType.UPDATE))
                            _itemKey = ProcessPopupNavigationHistory(_view, pMessage.pParam, pMessage.pRtnToken);

                        SysInfo.HelperPageInfo = pMessage.pNamespace == null ? pMessage.pViewType.FullName : pMessage.pNamespace;

                        if (_view != null) {
                            ViewModelBase _viewModel = (ViewModelBase)_view.DataContext;
                            if (_viewModel != null) {
                                Variable.CurrentPopupContentTypeKey = _viewModel.TypeKey;
                                _viewModel.IsPopup = true;
                                _viewModel.MenuFunctionCd = pMessage.pMenuFunctionCd;
                                _viewModel.LibraryName = pMessage.pLibraryName;
                                _viewModel.ClassNamespace = pMessage.pNamespace;
                                _viewModel.ParentTypeKey = pMessage.pParentTypeKey;
                                _viewModel.ParamIn = pMessage.pParam;
                            }

                            if (pMessage.IsPopupAutoLocation) {
                                Window _Popup;
                                if (pMessage.IsPopupCustomTitleBar)
                                    _Popup = new PopupBaseCustomWindow();
                                else
                                    _Popup = new PopupBaseWindowView();

                                // 用于Fix  Popup 可以跟番果 main page location (dual mon), e.g.查數易.
                                // false即 SizeToContent="WidthAndHeight",  true即SizeToContent="Width",Height="700"
                                // 如果用PopupBaseWindowView_Manual，則不會跟location,所以改用PopupBaseWindowView，但又太高，所以加上此判斷
                                if (pMessage.IsFixedHeight) {
                                    _Popup.SizeToContent = SizeToContent.Width;
                                    _Popup.Height = 700;
                                }

                                Messenger.Default.Send(new PopupBindingMessage() {
                                    pView = _view,
                                    pWindow = _Popup,
                                    pParam = pMessage.pParam,
                                    pAuthorized = pMessage.pAuthorized,
                                    IsPopupButton = pMessage.IsPopupButton,
                                    IsFullScreen = pMessage.IsPopupFullScreen,
                                    pActionType = pMessage.pActionType,
                                    pTypeKey = _viewModel == null ? "" : _viewModel.TypeKey,
                                    pTitleBarText = pMessage.pTitleBarText
                                });

                                for (int i = 2; i <= Application.Current.Windows.Count; i++) {
                                    if (Application.Current.Windows[Application.Current.Windows.Count - i].IsActive) {
                                        _Popup.Owner = Application.Current.Windows[Application.Current.Windows.Count - i];
                                        i = Application.Current.Windows.Count + 1;
                                    }
                                }

                                _viewModel.Preload();
                                UpdateValuesWithViewModelData(_view);

                                if (_Popup.ShowDialog() == true) {
                                    Messenger.Default.Send(new PopupReturnMessage() {
                                        pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                        pResultModel = ((ViewModelBase)_view.DataContext).ParamOut,
                                        pResult = PopupResultType.Success
                                    }, pMessage.pRtnToken);

                                    RemovePopupHistory(_itemKey, pMessage.pMenuFunctionCd);
                                }
                                else {
                                    Messenger.Default.Send(new PopupReturnMessage() {
                                        pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                        pResult = PopupResultType.Cancel,
                                    }, pMessage.pRtnToken);
                                }
                            }
                            else {
                                Window _Popup;
                                if (pMessage.IsPopupCustomTitleBar)
                                    _Popup = new PopupBaseCustomWindow();
                                else
                                    _Popup = new PopupBaseWindowView_Manual();
                                Messenger.Default.Send(new PopupBindingMessage() {
                                    pView = _view,
                                    pWindow = _Popup,
                                    pParam = pMessage.pParam,
                                    pAuthorized = pMessage.pAuthorized,
                                    IsPopupButton = pMessage.IsPopupButton,
                                    IsFullScreen = pMessage.IsPopupFullScreen,
                                    pScrollBarVisibility = pMessage.pScrollBarVisibility,
                                    pActionType = pMessage.pActionType,
                                    pTitleBarText = pMessage.pTitleBarText
                                });

                                for (int i = 2; i <= Application.Current.Windows.Count; i++) {
                                    if (Application.Current.Windows[Application.Current.Windows.Count - i].IsActive) {
                                        _Popup.Owner = Application.Current.Windows[Application.Current.Windows.Count - i];
                                        i = Application.Current.Windows.Count + 1;
                                    }
                                }

                                _viewModel.Preload();
                                UpdateValuesWithViewModelData(_view);

                                if (_Popup.ShowDialog() == true) {
                                    Messenger.Default.Send(new PopupReturnMessage() {
                                        pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                        pResultModel = ((ViewModelBase)_view.DataContext).ParamOut,
                                        pResult = PopupResultType.Success
                                    }, pMessage.pRtnToken);

                                    RemovePopupHistory(_itemKey, pMessage.pMenuFunctionCd);
                                }
                                else {
                                    Messenger.Default.Send(new PopupReturnMessage() {
                                        pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                        pResult = PopupResultType.Cancel,
                                    }, pMessage.pRtnToken);
                                }
                            }
                        }
                        else {
                            Messenger.Default.Send(new PopupReturnMessage() {
                                pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                pResult = PopupResultType.Error
                            }, pMessage.pRtnToken);
                        }

                        #endregion PopUp

                        break;

                    case CallMethod.FlowPopup:

                        #region FlowPopup

                        if (pMessage.pViewType != null)
                            //_view = CreateUserControlFromAssembly(pMessage.pViewType.FullName, pMessage.pViewType.Module.Name, null, true);
                            _view = (BaseCore)Activator.CreateInstance(pMessage.pViewType);
                        else
                            _view = CreateUserControlFromAssembly(pMessage.pNamespace, pMessage.pLibraryName, null, true);

                        SysInfo.HelperPageInfo = pMessage.pNamespace == null ? pMessage.pViewType.FullName : pMessage.pNamespace;
                        if (_view != null) {
                            ViewModelBase _viewModel = (ViewModelBase)_view.DataContext;
                            Variable.CurrentPopupContentTypeKey = _viewModel.TypeKey;
                            _viewModel.MenuFunctionCd = pMessage.pMenuFunctionCd;
                            _viewModel.LibraryName = pMessage.pLibraryName;
                            _viewModel.ClassNamespace = pMessage.pNamespace;
                            _viewModel.ParentTypeKey = pMessage.pParentTypeKey;

                            PopupFlowWindowView _Popup = new PopupFlowWindowView();
                            Messenger.Default.Send(new PopupBindingMessage() {
                                pView = _view,
                                pWindow = _Popup,
                                pFlowParam = pMessage.pFlowParam,
                                pParam = pMessage.pParam,
                                pAuthorized = pMessage.pAuthorized,
                                IsPopupButton = pMessage.IsPopupButton,
                                pActionType = pMessage.pActionType
                            });

                            for (int i = 2; i <= Application.Current.Windows.Count; i++) {
                                if (Application.Current.Windows[Application.Current.Windows.Count - i].IsActive) {
                                    _Popup.Owner = Application.Current.Windows[Application.Current.Windows.Count - i];
                                    i = Application.Current.Windows.Count + 1;
                                }
                            }

                            _viewModel.Preload();
                            UpdateValuesWithViewModelData(_view);

                            if (_Popup.ShowDialog() == true) {
                                Messenger.Default.Send(new PopupReturnMessage() {
                                    pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                    pResultModel = ((ViewModelBase)_view.DataContext).ParamOut,
                                    pResult = PopupResultType.Success
                                }, pMessage.pRtnToken);
                            }
                            else {
                                Messenger.Default.Send(new PopupReturnMessage() {
                                    pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                    pResult = PopupResultType.Cancel,
                                }, pMessage.pRtnToken);
                            }
                        }
                        else {
                            Messenger.Default.Send(new PopupReturnMessage() {
                                pFunctionCd = ((ViewModelBase)_view.DataContext).FunctionCd,
                                pResult = PopupResultType.Error
                            }, pMessage.pRtnToken);
                        }

                        #endregion FlowPopup

                        break;
                }
            });
        }

        private void UpdateValuesWithViewModelData(BaseCore pVM) {
            NavigateHistory _nh = NavigateHistoryViewModel.NavigateHistoryList.Where(w => w.View.GetType() == pVM.GetType()).FirstOrDefault();
            if (_nh != null && pVM != null && pVM.DataContext as ViewModelBase != null) {
                _nh.TitleName = (pVM.DataContext as ViewModelBase).TitleName;
            }
        }

        private List<NavigationItemModel> ProcessNavigationHistory(BaseCore pTargetView, List<NavigationItemModel> pNimList, string pNamespace, string pLibraryName, ActionType pActionType, string pKey, ModelBase pParam) {
            ViewModelBase _previousVM = null;

            if (CurrentView != null)
                _previousVM = (ViewModelBase)CurrentView.DataContext;

            if (_previousVM != null) {
                if (_previousVM != null) {
                    if (_previousVM.NavigationItemList != null && !pActionType.HasFlag(ActionType.NAVIGATE)) {
                        pNimList = _previousVM.NavigationItemList;
                    }
                }

                _previousVM.LastActiveTime = DateTime.Now;
            }

            if (pTargetView == null)
                CurrentView = CreateUserControlFromAssembly(pNamespace, pLibraryName, pKey);
            else
                CurrentView = pTargetView;

            ViewModelBase _currentVM = (ViewModelBase)CurrentView.DataContext;


            if (_currentVM.FunctionCd == "MARKERDTLV2" && _previousVM.FunctionCd != "MARKERLST") {
                pNimList = new List<NavigationItemModel>();
            }

            if (_currentVM.FunctionCd == "CHIPTRAN_B_DTL") {
                pNimList = new List<NavigationItemModel>();
            }

            if (_currentVM != null) {
                if (TypeList.AgentHistory.Contains(_currentVM.FunctionCd)) {
                    if (pParam != null && pParam.bRt != null) {
                        AgentNavigateHistory _anh = pParam.bRt.CastWithPropertyNames<AgentNavigateHistory>();

                        if (!string.IsNullOrEmpty(_anh.pAgentCode)) {
                            string _agentCode = _anh.pAgentCode;

                            _anh = _currentVM.CastWithPropertyNames<AgentNavigateHistory>();
                            _anh.pAgentCode = _agentCode;
                            _anh.View = (BaseCore)CurrentView;
                            if (pActionType != ActionType.SWITCH) __agentNavigateHistoryViewModel.AddHistory(_anh);
                            AgentSummaryLightControl.DataContext = (ViewModelBase)CurrentView.DataContext;
                        }
                    }
                }
                else if (LoginInfo.RoleFunctionList.Where(w => w.wActionType == "MENU" && w.wFunctionCd == _currentVM.FunctionCd).Any()) {
                    NavigateHistory _nh = _currentVM.CastWithPropertyNames<NavigateHistory>();

                    _nh.View = (BaseCore)CurrentView;
                    if (pActionType != ActionType.SWITCH) __navigateHistoryViewModel.AddHistory(_nh);
                }
            }

            return pNimList;
        }

        private string ProcessPopupNavigationHistory(BaseCore pTargetView, ModelBase pParam, string pRtnToken) {
            if (pTargetView != null && pTargetView.DataContext != null) {
                ViewModelBase _targetVM = (ViewModelBase)pTargetView.DataContext;

                if (_targetVM != null) {
                    if (TypeList.AgentHistory.Contains(_targetVM.FunctionCd)) {
                        if (pParam != null && pParam.bRt != null) {
                            AgentNavigateHistory _anh = pParam.bRt.CastWithPropertyNames<AgentNavigateHistory>();

                            if (!string.IsNullOrEmpty(_anh.pAgentCode)) {
                                string _agentCode = _anh.pAgentCode;

                                _anh = _targetVM.CastWithPropertyNames<AgentNavigateHistory>();
                                _anh.pAgentCode = _agentCode;
                                _anh.View = (BaseCore)pTargetView;
                                _anh.IsPopup = true;
                                _anh.RtnToken = pRtnToken;
                                __agentNavigateHistoryViewModel.AddHistory(_anh);
                                AgentSummaryLightControl.DataContext = (ViewModelBase)pTargetView.DataContext;
                            }

                            return _anh.ItemKey ?? "";
                        }
                    }
                    else {
                        NavigateHistory _nh = _targetVM.CastWithPropertyNames<NavigateHistory>();

                        _nh.View = (BaseCore)pTargetView;
                        _nh.IsPopup = true;
                        _nh.RtnToken = pRtnToken;
                        __navigateHistoryViewModel.AddHistory(_nh);

                        return _nh.ItemKey;
                    }
                }
            }

            return "";
        }

        private void RemovePopupHistory(string pItemKey, string pFunctionCd) {
            if (TypeList.AgentHistory.Contains(pFunctionCd)) {
                __agentNavigateHistoryViewModel.RemoveHistory(pItemKey);
            }
            else {
                __navigateHistoryViewModel.RemoveHistory(pItemKey);
            }
        }

        private List<NavigationItemModel> ProcessNavigationBar(ViewModelBase pCurrentVM, List<NavigationItemModel> pNimList) {
            List<NavigationItemModel> _qList = pNimList.Where(w => w.TargetNamespace == pCurrentVM.ClassNamespace).ToList();

            if ((new string[] { "MARKERDTLV2" }.Contains(pCurrentVM.FunctionCd) || pCurrentVM.ClassNamespace == "RollsMary.Store.View.ChipTranDtlView")
                && pNimList.Count() == 0

                ) {
                return pNimList;
            }


            if (!_qList.Any()) {
                NavigationItemModel _nim = new NavigationItemModel() {
                    Title = string.IsNullOrEmpty(pCurrentVM.TitleName) ? pCurrentVM.TypeKey : pCurrentVM.TitleName,
                    MenuFunctionCd = pCurrentVM.MenuFunctionCd,
                    TargetLibraryName = pCurrentVM.LibraryName,
                    TargetNamespace = pCurrentVM.ClassNamespace,
                    TargetRequestModel = pCurrentVM.Get_RequestModel(),
                    TargetViewModelType = pCurrentVM.GetType(),
                    TargetViewModelTypeKey = pCurrentVM.TypeKey
                };

                pNimList.Add(_nim);
            }
            else {
                int _deleteIdx = pNimList.IndexOf(_qList.FirstOrDefault());
                int _lastIdx = pNimList.Count() - 1;

                for (int i = _lastIdx; i > _deleteIdx; i--) {
                    pNimList.RemoveAt(i);
                }
            }

            return pNimList;
        }

        private static Dictionary<string, Assembly> __dllCacheDict = new Dictionary<string, Assembly>();
        /// <summary>
        /// pNamespace -- Class namespace of that type, including the class name
        /// pLibraryName -- Assembly name of that type
        /// </summary>
        /// <param name="pNamespace"></param>
        /// <param name="pLibraryName"></param>
        /// <returns></returns>
        private BaseCore CreateUserControlFromAssembly(string pNamespace, string pLibraryName, string pKey, bool pIsPopup = false) {
            UserControl _uc = null;
            Assembly _assembly = null;
            try {
                string DllPath = System.Windows.Forms.Application.StartupPath + "\\" + pLibraryName;
                if (pNamespace != null && !pNamespace.Contains("PopupActionByView")) {
                    SysInfo.HelperPageInfo = pNamespace;
                }

                // Get the dynamic type on the basis of Namespace and Dll path of the assembly. We are loading one namespace at a time from the assembly so using same combination to store it in the memore for future use.
                DynamicType _cachedType = null;
                if (pIsPopup) {
                    _cachedType = DynamicTypeList_Popup.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace) && tll.InUse == false).FirstOrDefault();
                }
                else {
                    _cachedType = DynamicTypeList.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace)).FirstOrDefault();
                }

                Type _type = null;
                bool _canCreateObject = false;
                if (_cachedType != null) {
                    _type = _cachedType.LoadedType;
                    _assembly = _cachedType.CustomAssembly;
                }
                else {
                    // To find out the existing dll if already loaded for other namespace.
                    var _cachedDll = DynamicTypeList.Where(tll => tll.Path == DllPath).FirstOrDefault();
                    if (_cachedDll != null && !DllPath.Contains("CRM"))
                        _assembly = _cachedDll.CustomAssembly;
                    else
                        _assembly = Assembly.LoadFrom(DllPath);

                    //InCase
                    if (_assembly == null) {
                        _assembly = Assembly.LoadFrom(DllPath);
                    }

                    _type = Type.GetType(pNamespace + "," + _assembly);
                }

                if (pKey == null) {
                    //Special Handle AgentSummary
                    if (_cachedType != null && _cachedType.UC != null && !new string[] { "RollsMary.Agent.View.AgentSummaryMainView" }.Contains(_cachedType.Namespace) && !_cachedType.Namespace.Contains("CRM") && !_cachedType.Namespace.Contains("RollsMary.Base.View.Popup.PopupActionByView")) {
                        //Not Handle Popup First
                        if (pIsPopup) {
                            //Rollback
                            _uc = (UserControl)Activator.CreateInstance(_type);

                            //_uc = _cachedType.UC;
                            //((ViewModelBase)_uc.DataContext).ParentWindow = null;
                            //((BaseCore)_uc).ResetViewModel();

                            ////Case when Code Not Ready
                            //if (_uc.DataContext == null) {
                            //    DynamicTypeList_Popup.Remove(_cachedType);
                            //    _cachedType = null;
                            //    _uc = (UserControl)Activator.CreateInstance(_type);
                            //    _canCreateObject = true;
                            //} else {
                            //    _cachedType.Key = ((ViewModelBase)_uc.DataContext).TypeKey;
                            //    _cachedType.InUse = true;
                            //}
                        }
                        else {
                            //Check Case when call same view > do nth
                            _uc = _cachedType.UC;
                            if (CurrentView != _uc) {
                                ((BaseCore)_uc).ResetViewModel();

                                //Case when Code Not Ready
                                if (_uc.DataContext == null) {
                                    DynamicTypeList.Remove(_cachedType);
                                    _cachedType = null;
                                    _uc = (UserControl)Activator.CreateInstance(_type);
                                    _canCreateObject = true;
                                }
                                else {
                                    _cachedType.Key = ((ViewModelBase)_uc.DataContext).TypeKey;
                                }
                            }
                        }
                    }
                    else if (pNamespace == "RollsMary.Agent.View.AgentSummaryMainView") {
                        bool _reuse = false;
                        foreach (var item in __agentsummarypool) {
                            if (DynamicTypeList.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace) && tll.Key == item.Key).Count() == 0
                                && DynamicTypeList_Popup.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace) && tll.Key == item.Key && tll.InUse == true).Count() == 0) {
                                _reuse = true;

                                if (!pIsPopup) {
                                    CurrentView = null;
                                }

                                _uc = item.LoadedView;
                                ((BaseCore)_uc).ResetViewModel();
                                item.Key = ((ViewModelBase)_uc.DataContext).TypeKey;
                                continue;
                            }
                        }

                        if (!_reuse) {
                            _uc = (UserControl)Activator.CreateInstance(_type);
                            __agentsummarypool.Add(new DynamicUC() { Key = ((ViewModelBase)_uc.DataContext).TypeKey, LoadedView = _uc });

                        }

                        _canCreateObject = true;
                    }
                    else {
                        _uc = (UserControl)Activator.CreateInstance(_type);

                        //Rollback
                        //_canCreateObject = true;
                    }
                }
                else {
                    if (DynamicTypeList.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace) && tll.Key == pKey).Count() > 0) {
                        _uc = DynamicTypeList.Where(tll => tll.Path == DllPath && string.Equals(tll.Namespace, pNamespace) && tll.Key == pKey).FirstOrDefault().UC;
                    }
                    else {
                        _uc = (UserControl)Activator.CreateInstance(_type, pKey);

                        //Rollback
                        //_canCreateObject = true;
                    }
                }

                if (_canCreateObject) {
                    if (_uc.DataContext != null) {
                        pKey = ((ViewModelBase)_uc.DataContext).TypeKey;
                    }
                    if (pIsPopup) {
                        DynamicTypeList_Popup.Add(new DynamicType() { Path = DllPath, LoadedType = _type, Key = pKey, UC = _uc, CustomAssembly = _assembly, Namespace = pNamespace, InUse = true });

                    }
                    else {
                        DynamicTypeList.Add(new DynamicType() { Path = DllPath, LoadedType = _type, Key = pKey, UC = _uc, CustomAssembly = _assembly, Namespace = pNamespace });

                    }
                }

            }
            catch (Exception _ex) {
                LogFatal(_ex.Message);

                _uc = null;
            }

            return (BaseCore)_uc;
        }

        private void AddControlsView() {
            AgentSummarySearchControl = CreateUserControlFromAssembly("RollsMary.Agent.View.AgentSummarySearchView", "RollsMary.Agent.dll", null);
            AgentSummaryLightControl = CreateUserControlFromAssembly("RollsMary.Agent.View.UserControls.AgentSummaryLightView", "RollsMary.Agent.dll", null);
        }

        private void CreateControlsViewModelInstance() {
            __agentNavigateHistoryViewModel = ViewModelLocator.AgentNavigateHistory(null);

            __navigateHistoryViewModel = ViewModelLocator.NavigateHistory(null);

            __navigationBarViewModel = ViewModelLocator.NavigationBar(null);
        }

        private void OnSelectAgentNavigateHistoryMessage(SelectAgentNavigateHistoryMessage pMessage) {
            if (__agentNavigateHistoryViewModel != null) {
                BaseCore _bc = (BaseCore)(__agentNavigateHistoryViewModel.CurrentAgentNavigateHistory.View);
                if (_bc != null && _bc.DataContext != null) {
                    ViewModelBase _vmb = _bc.DataContext as ViewModelBase;
                    if (_vmb != null && _vmb.NavigationItemList != null && _vmb.NavigationItemList.Count() > 0) {
                        __navigationBarViewModel.NavigationItemDataList = new ObservableCollection<NavigationItemModel>(_vmb.NavigationItemList);
                        NavigationItemModel _targetNim = _vmb.NavigationItemList.Last();

                        if (_targetNim != null && !string.IsNullOrEmpty(_targetNim.TargetNamespace) && !string.IsNullOrEmpty(_targetNim.TargetLibraryName) && !string.IsNullOrEmpty(_targetNim.TargetViewModelTypeKey)) {
                            CurrentView = CreateUserControlFromAssembly(_targetNim.TargetNamespace, _targetNim.TargetLibraryName, _targetNim.TargetViewModelTypeKey);

                            if (__agentNavigateHistoryViewModel.CurrentAgentNavigateHistory.LastUpdateTime.AddMinutes(5) <= DateTime.UtcNow.AddHours(8)) {
                                if (CurrentView != null && CurrentView.GetType().ToString().Contains("AgentSummaryView")) {
                                    ViewModelBase _agentVM = CurrentView.DataContext as ViewModelBase;
                                    if (_agentVM != null) {
                                        _agentVM.Run_SearchCommand();
                                    }
                                }
                            }
                        }

                        __agentNavigateHistoryViewModel.CurrentAgentNavigateHistory.LastUpdateTime = DateTime.Now;
                    }
                    else {
                        CurrentView = __agentNavigateHistoryViewModel.CurrentAgentNavigateHistory.View;
                    }
                }
            }
        }

        private void OnSelectNavigateHistoryMessage(SelectNavigateHistoryMessage pMessage) {
            if (__navigateHistoryViewModel != null) {
                if (__navigateHistoryViewModel.CurrentNavigateHistory.IsPopup) {
                    PopupBaseWindowView_Manual _Popup = new PopupBaseWindowView_Manual();
                    BaseCore _bc = (BaseCore)(__navigateHistoryViewModel.CurrentNavigateHistory.View);
                    if (_bc != null) {
                        ViewModelBase _vmb = (ViewModelBase)_bc.DataContext;
                        if (_vmb != null) {
                            Messenger.Default.Send(new PopupBindingMessage() {
                                pView = _bc,
                                pWindow = _Popup,
                                pParam = _vmb != null ? _vmb.ParamIn : null,
                                pAuthorized = _vmb.Authorized,
                                IsPopupButton = true,
                                pActionType = _vmb.PageActionType
                            });

                            _Popup.Owner = Application.Current.Windows[Application.Current.Windows.Count - 2];

                            //_viewModel.Preload();
                            //UpdateValuesWithViewModelData(_view);

                            if (_Popup.ShowDialog() == true) {
                                Messenger.Default.Send(new PopupReturnMessage() {
                                    pFunctionCd = _vmb.FunctionCd,
                                    pResultModel = _vmb.ParamOut,
                                    pResult = PopupResultType.Success
                                }, __navigateHistoryViewModel.CurrentNavigateHistory.RtnToken);

                                RemovePopupHistory(__navigateHistoryViewModel.CurrentNavigateHistory.ItemKey, _vmb.FunctionCd);
                            }
                            else {
                                Messenger.Default.Send(new PopupReturnMessage() {
                                    pFunctionCd = _vmb.FunctionCd,
                                    pResult = PopupResultType.Cancel,
                                }, __navigateHistoryViewModel.CurrentNavigateHistory.RtnToken);
                            }
                        }
                    }
                }
                else {
                    CurrentView = (BaseCore)(__navigateHistoryViewModel.CurrentNavigateHistory.View);
                }

                if (CurrentView != null) {
                    ViewModelBase _currentVM = (ViewModelBase)CurrentView.DataContext;
                    if (_currentVM != null)
                        __navigationBarViewModel.NavigationItemDataList = new ObservableCollection<NavigationItemModel>(_currentVM.NavigationItemList);
                }
            }
        }

        private void OnVersionUpdateMessage(UpdateVersionMessage pMessage) {
            if (pMessage.Version != SysInfo.SysVer) {
                string _str = Lang.txtSystem + Lang.txtWill + Lang.txtProcess + Lang.txtUpdate + ", " + Lang.global_txtAskConfirm + Lang.txtStart + "?";
                if (pMessage.ForceUpdate == 'Y') {
                    //Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
                    //        (ThreadStart)delegate () {
                    while (true) {
                        if (MessageBox.Show(_str, Lang.txtSystem + Lang.txtUpdate, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                            ApplicationUpdateChecker.CheckUpdate("", true, LoginInfo.wCompLocationGrp);
                            break;
                        }
                        else {
                            Thread.Sleep(30000);
                        }
                    }
                    //}
                    //);
                }
                else {
                    if (MessageBox.Show(_str, Lang.txtSystem + Lang.txtUpdate, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        ApplicationUpdateChecker.CheckUpdate("", true, LoginInfo.wCompLocationGrp);
                    }
                }
            }
        }

        private void OnQNDataMessage(QNDataMessage pMessage) {
            List<QNDataModel> _lst = new List<QNDataModel>();
            _lst.Add(pMessage.CastWithPropertyNames<QNDataModel>());

            //Ignore return result, not neccessary to analyse
            __repository.SetQNData(new SetQNDataRt() { pQNDataList = _lst.ToArray() });
        }

        private void OnSignalRMessage(SignalRMessage pMessage) {
            if (pMessage.Type == SignalRMessage.SignalRMessageType.CONNECTION_STATE_CHANGED) {
                NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog.config", true);
                NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
                _Log.Trace(string.Format("{0}, DateTime{1}", "!!!!SignalR " + (pMessage.IsConnected ? "Connected" : "Disconnected"), DateTime.Now));

                SignalRConnected = pMessage.IsConnected;
                SysInfo.SignalRConnected = pMessage.IsConnected;
            }
        }

        private void OnUpdateCurrencyPeriodMessage(UpdateCurrencyPeriodMessage pMessage) {
            //GetCurrListToCurrRp _rp = __repository.GetCurrListToCurr(new GetCurrListRt() {
            //    pCurrCode = "",
            //    pLineGrp = "",
            //    pToCurrCode = "HKD",
            //    pYearMth = ""
            //});

            //List<Share.Models.CurrencyModel> _lst = new List<Share.Models.CurrencyModel>();

            //if (_rp.wLst != null)
            //    _rp.wLst.ToList().ForEach(e => _lst.Add(e.CastWithPropertyNames<Share.Models.CurrencyModel>()));

            //SysInfo.CurrencyList = _lst;

            GetCurrListToCurrRp _rpAll = __repository.GetCurrListToCurr(new GetCurrListRt() {
                pCurrCode = "",
                pLineGrp = "",
                pToCurrCode = "",
                pYearMth = ""
            });

            List<CurrencyModel> _lstAll = new List<CurrencyModel>();

            if (_rpAll.wLst != null)
                _rpAll.wLst.ToList().ForEach(e => _lstAll.Add(e.CastWithPropertyNames<CurrencyModel>()));

            SysInfo.CurrencyList_All = _lstAll;
            SysInfo.CurrencyList = _lstAll.Where(q => q.wToCurrCode == "HKD").ToList();
        }

        private void OnUpdateFunctionMessage(UpdateFunctionMessage pMessage) {
            List<RoleFunctionModel> _convertList = new List<Share.Models.RoleFunctionModel>();

            if (LoginInfo.wIsOffline) {
                GetRoleFunctionList_OfflineRp _rp = __repository.GetRoleFunctionList_Offline(LoginInfo.wUserId);
                _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RoleFunctionModel>()));
            }
            else {
                GetRoleFunctionListRp _rp = __repository.GetRoleFunctionList(LoginInfo.wUserId);
                _rp.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<RoleFunctionModel>()));
            }

            LoginInfo.RoleFunctionList = _convertList;
        }

        private void OnUpdateSysTableMessage(UpdateSysTableMessage pMessage) {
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
        }

        private void OnUpdateUserSettingsMessage(UpdateUserSettingsMessage pMessage) {
            if (pMessage.pUserID == LoginInfo.wUserId) {
                GetLoginInfoRt _rt = new GetLoginInfoRt() {
                    wCompMainNo = LoginInfo.wCompMainNo,
                    wCageMainCodeIn = LoginInfo.wCageMainCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wLineGrp = LoginInfo.wLineGrp,
                    wAdj_Date = null,
                    wAdj_Shift = null,
                    wUsrRid = LoginInfo.wUserRid
                };

                GetLoginInfoRp _rtn = __repository.GetLoginInfo(_rt);

                if (_rtn.mLoginInfo != null) {
                    LoginInfo.wUserId = _rtn.mLoginInfo.wUserId;
                    LoginInfo.wCageCName = _rtn.mLoginInfo.wCageCName;
                    LoginInfo.wCageCode = _rtn.mLoginInfo.wCageCode;
                    LoginInfo.wCageMainCName = _rtn.mLoginInfo.wCageMainCName;
                    LoginInfo.wCompMainNo = _rtn.mLoginInfo.wCompMainNo;
                    LoginInfo.wCageMainCodeIn = _rtn.mLoginInfo.wCageMainCodeIn;
                    LoginInfo.wCompCName = _rtn.mLoginInfo.wCompCName;
                    LoginInfo.wCompNo = _rtn.mLoginInfo.wCompNo;
                    LoginInfo.wCounter = _rtn.mLoginInfo.wCounter;
                    LoginInfo.wCurrCode = _rtn.mLoginInfo.wCurrCode;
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
                    LoginInfo.wIsOverseaLocation = _rtn.mLoginInfo.wIsOverseaLocation;
                    LoginInfo.wCheckActionMode = _rtn.mLoginInfo.wCheckActionMode ?? '1';
                    LoginInfo.wRoleCd = _rtn.mLoginInfo.wRoleCd;
                    LoginInfo.wCompShortName = _rtn.mLoginInfo.wCompShortName;
                    LoginInfo.wCompMainShortName = _rtn.mLoginInfo.wCompMainShortName;
                    LoginInfo.wCageShortName = _rtn.mLoginInfo.wCageShortName;
                    LoginInfo.wCageMainShortName = _rtn.mLoginInfo.wCageMainShortName;
                    LoginInfo.wLastMthEndYearMth = _rtn.mLoginInfo.wLastMthEndYearMth;
                    LoginInfo.wDeptRid = _rtn.mLoginInfo.wDeptRid;
                    LoginInfo.wTeamRid = _rtn.mLoginInfo.wTeamRid;
                    LoginInfo.wTeamName = _rtn.mLoginInfo.wTeamName;
                }

                GetDeptNotificationCount();
            }
        }

        private void OnUpdateCustomerTelebetLogMessage(UpdateCustomerTelebetLogMessage pMessage) {
            GetCustomerCountTelebetTran();
        }

        private void OnUpdateCustExtRollRequestMessage(UpdateCustExtRollRequestMessage pMessage) {
            GetCustExtRollRequestCount();
        }

        private void OnUpdateDeptNotificationMessage(UpdateDeptNotificationMessage pMessage) {
            GetDeptNotificationCount();
        }

        private void OnRemoveDynamicType(RemoveDynamicTypeMessage pMessage) {
            if (pMessage.pIsPopup) {
                DynamicType _cachedType = MainViewModel.DynamicTypeList_Popup.Where(q => q.Key == pMessage.pTypeKey).FirstOrDefault();
                if (_cachedType != null) {
                    _cachedType.InUse = false;
                    if (_cachedType.Namespace == "RollsMary.Agent.View.AgentSummaryMainView") {
                        MainViewModel.DynamicTypeList.Remove(_cachedType);
                        _cachedType = null;
                    }
                }
            }
            else {
                DynamicType _cachedType = MainViewModel.DynamicTypeList.Where(q => q.Key == pMessage.pTypeKey).FirstOrDefault();
                if (_cachedType != null) {
                    MainViewModel.DynamicTypeList.Remove(_cachedType);
                    _cachedType = null;
                }
            }
        }

        private void timer_Tick(object sender, EventArgs e) {
            __timer.Stop();
            CallAppUpdate();
            __timer.Start();
        }

        private void OnRemoteRollingCommand() {
            //Messenger.Default.Send(new FunctionMessage() {
            //    pNamespace = "RollsMary.Rolling.View.RemoteOperationLst",
            //    pLibraryName = "RollsMary.Rolling.dll",
            //    pMenuFunctionCd = ViewModelCode.REMOTEOPERATIONLST
            //});
            RemoteRollingCnt = 0;
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RemoteOperationLst", "", new ModelBase() { });
        }

        private void OnStartTrace() {
            Tracing = true;
            RollsMary.Share.Global.Variable.bIsTracing = true;
            RollsMary.Share.Global.Variable.TraceID = (RollsMary.Share.Global.Variable.TraceID == null) ? Environment.MachineName + DateTime.Now.ToString("yyyyMMddHHmmss") : RollsMary.Share.Global.Variable.TraceID;
            CreatePopup(typeof(Core.View.TraceRemarkView), "", new ModelBase() { }, false);
            //Messenger.Default.Send(new DialogMessage {
            //    dialogType = DialogType.Information,
            //    Message = "Start Trace. ID: " + RollsMary.Share.Global.Variable.TraceID,
            //    timeoutInMilliseconds = 3 * 1000,
            //    PopupCloseMsg = false
            //});
        }

        private void OnEndTrace() {
            Tracing = false;
            Messenger.Default.Send(new DialogMessage {
                dialogType = DialogType.Information,
                Message = "End Trace : " + RollsMary.Share.Global.Variable.TraceID,
                timeoutInMilliseconds = 3 * 1000,
                PopupCloseMsg = false
            });
            RollsMary.Share.Global.Variable.bIsTracing = false;
            RollsMary.Share.Global.Variable.TraceID = null;
            RollsMary.Share.Global.Variable.TraceRemark = null;
        }


        private void OnShowDevCommand() {
            string _msg = RollsMary.Share.Global.SysInfo.HelperPageInfo + "\n" + RollsMary.Share.Global.SysInfo.HelperCurrentMessage ?? string.Empty;
            //_msg += "\r\n" + SysInfo.StaffCardID + "(" + SysInfo.StaffCardCode + ")";
            MessageBox.Show(_msg);
            Clipboard.SetDataObject(_msg);
        }

        private void OnShowIVRCommand() {
            if (SysInfo.IVR == null || string.IsNullOrEmpty(SysInfo.IVR.wAgentCodeIn)) {
                ShowMessage(DialogType.Information, Lang.msgErrIVRAuthIncorrect);
            }
            else {
                ShowMessage(DialogType.Information, string.Concat(Lang.global_CurrentIVR, " ", SysInfo.IVR.wAgentCode_Display, "\r\n", Lang.wIVRAuthDt, " ", SysInfo.IVR.wExpireDateTime));
            }
        }

        public static string GetConfigValue(string pName) {
            string _rtn = string.Empty;
            try {
                if (System.Configuration.ConfigurationSettings.AppSettings[pName] != null) {
                    _rtn = System.Configuration.ConfigurationSettings.AppSettings[pName].ToString();
                }
            }
            catch { }
            return _rtn;
        }

        private async void GetMonitorPhoto(bool pIsChangeComp = false) {
            string filePath = string.Empty;
            GetDocumentLstRp _rp = await __repository.GetDocumentLst(new GetDocumentLstRt() { pCompNo = LoginInfo.wCompNo });
            if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                List<GetDocumentLstResult> _photoLst = _rp.wLst.ToList();
                filePath = GetCurrentPath() + @"Images\" + LoginInfo.wCompNo;
                if (Directory.Exists(filePath)) {
                    DirectoryInfo _di = new DirectoryInfo(filePath);
                    FileInfo[] fileInfos = _di.GetFiles();

                    //先判斷eDocument的圖片是否存在
                    foreach (var photo in _photoLst) {
                        if (fileInfos.Length > 0) {
                            for (int i = 0; i < fileInfos.Length; i++) {
                                if (ReferenceEquals((photo.wRefRID + "." + photo.wDocExt), fileInfos[i].Name))
                                    break;
                                else {
                                    //如果沒有找到，如果不是最後一個繼續找
                                    if (i != fileInfos.Length - 1)
                                        continue;
                                    //如果是最後一個的話,就創建一張圖片
                                    string _fileName = photo.wRefRID.ToString() + "." + photo.wDocExt;
                                    //此時圖片路徑
                                    string newPath = Path.Combine(filePath, _fileName);
                                    if (!File.Exists(newPath)) {
                                        using (FileStream fs = File.Create(newPath)) {
                                            byte[] bytes = photo.wFileData.Bytes;
                                            fs.Write(bytes, 0, bytes.Count() - 1);
                                        }
                                    }
                                }
                            }
                        }
                        else {
                            //當前路徑下沒有內容,直接創建圖片
                            string _fileName = photo.wRefRID.ToString() + "." + photo.wDocExt;
                            //此時圖片路徑
                            string newPath = Path.Combine(filePath, _fileName);
                            using (FileStream fs = File.Create(newPath)) {
                                byte[] bytes = photo.wFileData.Bytes;
                                fs.Write(bytes, 0, bytes.Count() - 1);
                            }
                        }

                        //判斷該文件夾下的文件是否在eDocument中,如果不在，就刪除該圖片
                        var photonameLst = _photoLst.Select(e => e.wRefRID + "." + e.wDocExt);
                        foreach (FileInfo fileInfo in fileInfos) {
                            if (photonameLst.Contains(fileInfo.Name))
                                continue;
                            else {
                                //在數據庫中找不到就刪除該圖片
                                File.Delete(fileInfo.FullName);
                            }
                        }
                    }
                }
                else {
                    DirectoryInfo direc = Directory.CreateDirectory(filePath);
                    foreach (var photo in _photoLst) {
                        //創建文件名
                        string _fileName = photo.wRefRID.ToString() + "." + photo.wDocExt;
                        //此時圖片路徑
                        string newPath = Path.Combine(filePath, _fileName);
                        using (FileStream fs = File.Create(newPath)) {
                            byte[] bytes = photo.wFileData.Bytes;
                            fs.Write(bytes, 0, bytes.Count() - 1);
                        }
                    }
                }
            }

            if (!string.IsNullOrEmpty(filePath)) {
                LoginInfo.wImgUrl = filePath;
                Func.SendMonitorImageUrl(filePath);
                if (!pIsChangeComp) {
                    Func.StartForMoniterMsgServer(App.Current.Dispatcher);
                }
            }
        }

        private async void GetCreditControlMessage() {
            Service.CoreRepository _repository = new Service.CoreRepository();
            bool IsPass = false;

            if (Share.Global.LoginInfo.wIsOffline) {
                GetRoleFunctionList_OfflineRp _rp_Offline = await _repository.GetRoleFunctionList_OfflineAsync(Share.Global.LoginInfo.wUserId);
                if (_rp_Offline.msg == "OK") {
                    if (_rp_Offline.wLst != null && _rp_Offline.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString() && w.wFunctionCd == ViewModelCode.CREDITCONTROLLSTV2.ToString()).ToList().Count() > 0) IsPass = true;

                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp_Offline.msg);
                }
            }
            else {

                GetRoleFunctionListRp _rp = await _repository.GetRoleFunctionListAsync(Share.Global.LoginInfo.wUserId);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString() && w.wFunctionCd == ViewModelCode.CREDITCONTROLLSTV2.ToString()).ToList().Count() > 0) IsPass = true;

                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }


            //GetRoleFunctionListRp _rp = await _repository.GetRoleFunctionListAsync(Share.Global.LoginInfo.wUserId);
            //if (_rp.msg == "OK") {
            //if (_rp.wLst != null && _rp.wLst.Where(w => w.wActionType == RoleFunctionActionType.MENU.ToString() && w.wFunctionCd == ViewModelCode.CREDITCONTROLLSTV2.ToString()).ToList().Count() > 0) {
            if (IsPass) {
                GetCreditControlAppointmentNoticeRp __PopupAppointmentNoticeRp =
                            await _repository.GetCreditControlAppointmentNotice();

                if (__PopupAppointmentNoticeRp.msg == "OK") {
                    if (__PopupAppointmentNoticeRp.wRecordCount > 0) {
                        var _GridView = new GridView();
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wCName") });
                        //_GridView.Columns.Add(new GridViewColumn { Header = Lang.wContactDate, DisplayMemberBinding = new Binding("wContactDate") { StringFormat = ConstantString.STR_DATE } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wTotalCreditDebit, DisplayMemberBinding = new Binding("wIOUOutstadningTTL") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.global_txtShortenMarker, DisplayMemberBinding = new Binding("wIOUOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.global_txtForeign, DisplayMemberBinding = new Binding("wIOUOutstandingF") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.global_txtOperate, DisplayMemberBinding = new Binding("wIOUOutstandingY") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wTotalPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.txtDayPassed, DisplayMemberBinding = new Binding("wDayPassed") });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wSolution, CellTemplate = Application.Current.FindResource("Template_Solution") as DataTemplate });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Response") as DataTemplate });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wAppointmentStatus, DisplayMemberBinding = new Binding("wAppointmentStatus") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CreditControlAppointmentStatusLst.Options } });
                        _GridView.Columns.Add(new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") });

                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupAppointmentNoticeRp.wLst),
                            pTitle = Lang.txtCreditControlNotice
                        });
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopupAppointmentNoticeRp.msg);
                }
            }
            //} else {
            //  ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            //}
        }

        private async void GetCashTransferRefundCount() {
            try {
                GetCashTransferRefundCountRt _rt = new GetCashTransferRefundCountRt() { pStatusKeys = new string[2] { CashTransferRefundStatus.PENDING, CashTransferRefundStatus.PROCESSING } };
                GetCashTransferRefundCountRp _u = await __repository.GetCashTransferRefundCountAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.Result == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetCashTransferRefundCountResult _data = _u.Result;
                        CashTransferRefundCnt = _data.Total ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetUnCompletedApprovedAgentApplicationCount() {
            if ((LoginInfo.wDept.Equals(DeptCode.CAGE.ToString()) && (SysInfo.mSysTable?.Any(r => CAGE_COMP_NO_SYS_ITEM_CODE.Equals(r.wItemCode) && LoginInfo.wCompNo == r.wCompNo && r.wValue.Equals("Y")) ?? false)) || LoginInfo.wDept.Equals(DeptCode.MEMBER.ToString()) ||
                LoginInfo.wDept.Equals(DeptCode.CENTRALCREDIT.ToString()) || LoginInfo.wDept.Equals(DeptCode.ACCOUNT.ToString())) {
                try {
                    GetUnCompletedApprovedAgentApplicationCountRt _rt = new GetUnCompletedApprovedAgentApplicationCountRt() {
                        pDeptCode = LoginInfo.wDept
                    };
                    GetUnCompletedApprovedAgentApplicationCountRp _u = await __repository.GetUnCompletedApprovedAgentApplicationCountAsync(_rt);
                    if (_u.msg == "OK") {
                        if (_u.Result == null) {
                            ShowMessage(DialogType.Information, Lang.txtNoData);
                        }
                        else {
                            AgentApplicationCnt = _u.Result.Total ?? 0;
                        }
                    }
                }
                catch (Exception _ex) {
                    ShowMessage(DialogType.Error, _ex.Message);
                }
            }
        }

        private async void GetPitRequestCount() {
            try {
                GetPitRequestCountRt _rt = new GetPitRequestCountRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn };
                GetPitRequestCountRp _u = await __repository.GetPitRequestCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetPitRequestCountResult _data = _u.wLst.FirstOrDefault();
                        PitCnt = _data.RequestCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetCFAPPRequestCount() {
            try {
                GetCFAgentApplicationCountRt _rt = new GetCFAgentApplicationCountRt() { pCompNo = LoginInfo.wCompNo };
                GetCFAgentApplicationCountRp _u = await __repository.GetCFAgentApplicationCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.Result == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        CFAPPCnt = _u.Result.Total ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetIRAPPRequestCount() {
            try {
                GetIRAgentApplicationCountRt _rt = new GetIRAgentApplicationCountRt() { pCompNo = LoginInfo.wCompNo };
                GetIRAgentApplicationCountRp _u = await __repository.GetIRAgentApplicationCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.Result == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        IRAPPCnt = _u.Result.Total ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetRemittanceTranExchangeCount() {
            try {
                GetRemittanceTranExchangeCountRt _rt = new GetRemittanceTranExchangeCountRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn };
                GetRemittanceTranExchangeCountRp _u = await __repository.GetRemittanceTranExchangeCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetRemittanceTranExchangeCountResult _data = _u.wLst.FirstOrDefault();
                        ExchangeCnt = _data.ExchangeCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetCustomerCountTelebetTran(bool pIsChangeComp = false) {
            try {
                GetCustomerCountTelebetTranRt _rt = new GetCustomerCountTelebetTranRt() { pCompNo = LoginInfo.wCompNo, pOperateType = "CAGE" };
                GetCustomerCountTelebetTranRp _u = await __repository.GetCustomerCountTelebetTran(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetCustomerCountTelebetTranResult _data = _u.wLst.FirstOrDefault();
                        TeleBCnt = _data.cnt ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetPokerTranCentreCount() {
            try {
                GetPokerTranCentreCountRt _rt = new GetPokerTranCentreCountRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn };
                GetPokerTranCentreCountRp _u = await __repository.GetPokerTranCentreCountAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null || _u.wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetPokerTranCentreCountResult _data = _u.wLst.FirstOrDefault();
                        PokerTranCentreCnt = _data.RecCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetHoldChipTranCount() {
            try {
                GetHoldChipTranCountRt _rt = new GetHoldChipTranCountRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn };
                GetHoldChipTranCountRp _u = await __repository.GetHoldChipTranCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null || _u.wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetHoldChipTranCountResult _data = _u.wLst.FirstOrDefault();
                        HoldChipTranCnt = _data.RecCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetTelebetTranFundInRequestCount() {
            try {
                GetTelebetTranFundInRequestCountRt _rt = new GetTelebetTranFundInRequestCountRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn };
                GetTelebetTranFundInRequestCountRp _u = await __repository.GetTelebetTranFundInRequestCountAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null || _u.wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        GetTelebetTranFundInRequestCountResult _data = _u.wLst.FirstOrDefault();
                        SCMv3TelbApprovalDtlCnt = _data.RecCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetTelebetTranListCount() {
            try {
                GetTelebetTranListCountRt _rt = new GetTelebetTranListCountRt() { pCompNo = LoginInfo.wCompNo };
                GetTelebetTranListCountRp _u = await __repository.GetTelebetTranListCountAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null) {
                        GetTelebetTranListCountResult _data = _u.wLst.FirstOrDefault();
                        SCMv3TelebTranLstCnt = _data.RecCount ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetTelebetV2TranCount() {
            try {
                GetTelebetV2TranCountRt _rt = new GetTelebetV2TranCountRt() { pCompNo = LoginInfo.wCompNo };
                GetTelebetV2TranCountRp _u = await __repository.GetTelebetV2TranCount(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null) {
                        GetTelebetV2TranCountResult _data = _u.wLst.FirstOrDefault();
                        TelbV2Cnt = _data.wCnt ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetDeptNotificationCount() {
            try {
                GetDeptNoticficationListRt _rt = new GetDeptNoticficationListRt() { pToCompNo = LoginInfo.wCompNo, pToDeptRid = (LoginInfo.wDeptRid ?? 0), pStatus = 'O' };
                GetDeptNoticficationListRp _u = await __repository.GetDeptNoticficationListAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null || _u.wLst.Count() <= 0) {
                        //ShowMessage(DialogType.Information, Lang.txtNoData);
                        DeptNotificationCnt = 0;
                    }
                    else {
                        GetDeptNoticficationListResult _data = _u.wLst.FirstOrDefault();
                        DeptNotificationCnt = _data.wCnt ?? 0;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetCustExtRollRequestCount() {
            try {
                GetCustExternalRollDtlRt _rt = new GetCustExternalRollDtlRt() {
                    pCompNo = LoginInfo.wCompNo,
                    pAgentCodeIn = "",
                    pCustomerRid = 0,
                    pCustExternalRollRid = 0,
                    pType = "BUYCHIP",
                    pStatus = 'O',
                    pSysStatus = 'I',
                    pLineGrp = LoginInfo.wLineGrp//2017-05-17 R#30577 加上wLineGrp處理
                };
                GetCustExternalRollDtlRp _u = await __repository.GetCustExternalRollDtl(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    }
                    else {
                        CustExtRollCnt = _u.wLst.Count();
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void GetDeviceList() {
            try {
                List<DeviceModel> _convertList = new List<DeviceModel>();
                GetDeviceListRt _rt = new GetDeviceListRt() {
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                };
                GetDeviceListRp _u = await __repository.GetDeviceListAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wRecordCount > 0) {
                        _u.wLst.ToList().ForEach(e => _convertList.Add(e.CastWithPropertyNames<DeviceModel>()));
                    }
                }

                SysInfo.DeviceLst = _convertList;
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        //獲取應用程序的安裝目錄
        private string GetCurrentPath() {
            Assembly asm = Assembly.GetExecutingAssembly();
            string path = asm.Location.Remove(asm.Location.LastIndexOf("\\")) + "\\";
            return path;
        }

        private void OnSetDefaultStaffCardReaderCommand() {
            Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
               (ThreadStart)delegate () {
                   if (MessageBox.Show(Lang.glabal_msgMultipleCardReaderDetected, Lang.global_txtAskConfirm, MessageBoxButton.OK) == MessageBoxResult.OK) {
                       using (CardReader _c = new CardReader()) {
                           string _staffCardReaderName = "";
                           string _agentCardRederName = "";

                           if (_c.SetDefaultStaffCardReader(ref _staffCardReaderName, ref _agentCardRederName)) {
                               if (!SaveCardReaderIDToRegistry(_staffCardReaderName, "StaffReader") || !SaveCardReaderIDToRegistry(_agentCardRederName, "AgentReader")) {
                                   ShowMessage(DialogType.Caution, Lang.glabal_msgMultipleCardReaderDetected_FAIL);
                               }
                               else
                                   ShowMessage(DialogType.Information, Lang.global_txtSuccess + Lang.global_btnSave + "\r\n員工讀卡器(" + _staffCardReaderName + ") \r\n" + "戶口讀卡器(" + _agentCardRederName + ")");
                           }
                           else {
                               ShowMessage(DialogType.Caution, Lang.glabal_msgMultipleCardReaderDetected_FAIL);
                           }
                       }
                   }
               }
           );
        }

        private void InitAndSaveCardReaderSettings() {
            //List<USBDeviceInfoModel> _readerList = GetUSBDevices();
            //if(_readerList.Count() <= 0) {
            //    ShowMessage(DialogType.Information, Lang.global_txtDetect + Lang.global_txtCannotAchieve + Lang.global_txtCardReader);
            //    return;
            //}

            object _obj = Registry.GetValue(ConstantString.REGPATH, "StaffReader", "");
            string _id = _obj == null ? "" : _obj.ToString();

            CardReader.StaffCardReaderName = _id;//_readerList.Where(w => w.DeviceID == _id).Select(s => s.DeviceName).FirstOrDefault() ?? "";

            _obj = Registry.GetValue(ConstantString.REGPATH, "AgentReader", "");
            _id = _obj == null ? "" : _obj.ToString();
            CardReader.CardReaderName = _id;//_readerList.Where(w => w.DeviceID == _id).Select(s => s.DeviceName).FirstOrDefault() ?? "";

            int _numOfReader = 0;
            using (CardReader _c = new CardReader()) {
                _numOfReader = _c.GetCardReaderList().Count();
            }

            if (_numOfReader > 1 && (string.IsNullOrEmpty(CardReader.StaffCardReaderName) || string.IsNullOrEmpty(CardReader.CardReaderName)))
                OnSetDefaultStaffCardReaderCommand();
            else {
                //if (_numOfReader == 1 && (!_readerList.Where(w => w.Description == CardReader.StaffCardReaderName || w.Description == CardReader.CardReaderName).Any()))
                if (_numOfReader == 1 && (string.IsNullOrEmpty(CardReader.StaffCardReaderName) && string.IsNullOrEmpty(CardReader.CardReaderName)))
                    OnSetDefaultSingleCardReaderCommand();
            }
        }

        private void ForceInitCardReaderSettings() {
            int _numOfReader = 0;
            using (CardReader _c = new CardReader()) {
                _numOfReader = _c.GetCardReaderList().Count();
            }

            if (_numOfReader > 1) {
                Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
                  (ThreadStart)delegate () {
                      if (MessageBox.Show(Lang.glabal_msgSecurityCardRead, Lang.global_txtAskConfirm, MessageBoxButton.OK) == MessageBoxResult.OK) {
                          using (CardReader _c = new CardReader()) {
                              string _staffCardReaderName = "";
                              string _agentCardRederName = "";

                              if (_c.SetDefaultStaffCardReader(ref _staffCardReaderName, ref _agentCardRederName)) {
                                  if (!SaveCardReaderIDToRegistry(_staffCardReaderName, "StaffReader") || !SaveCardReaderIDToRegistry(_agentCardRederName, "AgentReader")) {
                                      if (MessageBox.Show("沒有權限,系統關閉中", Lang.global_txtAskConfirm, MessageBoxButton.OK) == MessageBoxResult.OK) {
                                          Application.Current.Shutdown();
                                      }
                                  }
                                  else
                                      ShowMessage(DialogType.Information, Lang.global_txtSuccess + Lang.global_btnSave + "\r\n員工讀卡器(" + _staffCardReaderName + ")\r\n" + "戶口讀卡器(" + _agentCardRederName + ")");
                              }
                              else {
                                  if (MessageBox.Show("沒有權限,系統關閉中", Lang.global_txtAskConfirm, MessageBoxButton.OK) == MessageBoxResult.OK) {
                                      Application.Current.Shutdown();
                                  }
                              }
                          }
                      }
                  }
              );
            }
            else if (_numOfReader == 1) {
                using (CardReader _c = new CardReader()) {
                    string _name = _c.GetCardReaderList().FirstOrDefault();
                    if (!string.IsNullOrEmpty(_name))
                        if (SaveCardReaderIDToRegistry(_name, "StaffReader")) {
                            ShowMessage(DialogType.Information, Lang.global_txtSuccess + Lang.txtInsSave + ": 員工讀卡器(" + _name + ")");
                        }
                }
            }
        }

        private void InitCardReaderSettings() {
            int _numOfReader = 0;
            using (CardReader _c = new CardReader()) {
                _numOfReader = _c.GetCardReaderList().Count();
            }

            if (_numOfReader > 1)
                OnSetDefaultStaffCardReaderCommand();
            else if (_numOfReader == 1)
                OnSetDefaultSingleCardReaderCommand();
        }

        private void OnSetDefaultSingleCardReaderCommand() {
            Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
               (ThreadStart)delegate () {
                   bool _success = false;
                   if (MessageBox.Show(Lang.glabal_msgMultipleCardReaderDetected, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                       using (CardReader _c = new CardReader()) {
                           string _name = _c.GetCardReaderList().FirstOrDefault();
                           if (!string.IsNullOrEmpty(_name))
                               if (SaveCardReaderIDToRegistry(_name, "StaffReader")) {
                                   _success = true;
                                   ShowMessage(DialogType.Information, Lang.global_txtSuccess + Lang.txtInsSave + ": 員工讀卡器(" + _name + ")");
                               }
                       }
                   }
                   else {
                       using (CardReader _c = new CardReader()) {
                           string _name = _c.GetCardReaderList().FirstOrDefault();
                           if (!string.IsNullOrEmpty(_name))
                               if (SaveCardReaderIDToRegistry(_name, "AgentReader")) {
                                   _success = true;
                                   ShowMessage(DialogType.Information, Lang.global_txtSuccess + Lang.txtInsSave + ": 戶口讀卡器(" + _name + ")");
                               }
                       }
                   }

                   if (!_success)
                       ShowMessage(DialogType.Caution, Lang.glabal_msgMultipleCardReaderDetected_FAIL);
               }
           );
        }

        private bool SaveCardReaderIDToRegistry(string pReaderName, string pRegistryFieldName) {
            bool _rtn = true;

            //List<USBDeviceInfoModel> _readerList = GetUSBDevices();

            //if (_readerList.Count() > 0) {
            //    string _value = _readerList.Where(w => w.Description == pReaderName).Select(s => s.DeviceID).FirstOrDefault() ?? "";

            //    if (!string.IsNullOrEmpty(_value)) {
            //        Registry.SetValue(ConstantString.REGPATH, pRegistryFieldName, _value);
            //        _rtn = true;
            //    }
            //}
            Registry.SetValue(ConstantString.REGPATH, pRegistryFieldName, pReaderName);

            return _rtn;
        }

        private static List<USBDeviceInfoModel> GetUSBDevices() {
            List<USBDeviceInfoModel> _devices = new List<USBDeviceInfoModel>();

            ManagementObjectCollection collection;

            using (var searcher = new ManagementObjectSearcher(@"Select * From Win32_PnPEntity Where Description = 'ACR122 Smart Card Reader'"))
                collection = searcher.Get();

            foreach (var device in collection) {
                _devices.Add(new USBDeviceInfoModel(
                (string)device.GetPropertyValue("DeviceID"),
                (string)device.GetPropertyValue("PNPDeviceID"),
                (string)device.GetPropertyValue("Description")
                ));
            }

            collection.Dispose();
            return _devices;
        }

        private void OnShiftCutCommand() {
            try {
                //OnFunctionMessage(new FunctionMessage() {
                //    IsPopup = true,
                //    pViewType = typeof(Core.View.ShiftCutView)
                //});

                CreatePopup(typeof(Core.View.ShiftCutView), "", new ModelBase() { }, true);
            }
            catch (Exception) {
            }
        }

        private void OnAgentSummaryLightClickCommand() {
            ShowAgentSummaryLight = !__showAgentSummaryLight;
        }

        private void OnNavHistoryClickCommand() {
            ShowNavHistory = !__showNavHistory;
        }

        private void OnAddNewIOUCommand() {
            if (UcAgentCdVMCardReader != null) {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTL, new ModelBase() { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTL }, ActionType.INSERT);
                OnClearAgentFromCardReader();
            }
        }

        private void Call_FinancialCentre() {
            if (UcAgentCdVMCardReader != null) {
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, pDisplayType = FinancialDisplayType.ALL }, true, ActionType.NONE, false);
                OnClearAgentFromCardReader();
            }
        }

        private void QR_OnAddNewIOUCommand() {
            if (UcAgentCdVMCardReader != null) {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTL,
                    new ModelBase() { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTL, bData = SunAppsQRCodeVlaue }, ActionType.INSERT);
                OnClearAgentFromCardReader();
            }
        }

        private void QR_Call_FinancialCentre() {
            if (UcAgentCdVMCardReader != null) {
                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN",
                    new FinancialCentreModel { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, pDisplayType = FinancialDisplayType.ALL, bData = SunAppsQRCodeVlaue }, true, ActionType.NONE, false);
                OnClearAgentFromCardReader();
            }
        }

        private void QR_Call_RollingCentre() {
            if (UcAgentCdVMCardReader != null) {
                //if (SunAppsQRCodeVlaue.openType == "B") {

                //    CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL
                //           , new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }
                //           , new BPlayModel() { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bData = SunAppsQRCodeVlaue }, ActionType.INSERT);
                //    OnClearAgentFromCardReader();

                //} else {
                CreatePopup("RollsMary.Rolling.dll", "RollsMary.Rolling.View.RollingCenterDtlView", ViewModelCode.ROLLCENTERDTL
                       , new ModelBase() { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bActionType = ActionType.INSERT, bRowID = 0, bFunctionCd = FunctionCd, bData = SunAppsQRCodeVlaue }
                       , true, ActionType.NONE, false);
                OnClearAgentFromCardReader();

                //}
            }

        }

        private void QR_Call_Settlement() {
            if (UcAgentCdVMCardReader != null) {
                CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleTranComplexLstView", "",
                    new ModelBase { bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bData = SunAppsQRCodeVlaue }, ActionType.INSERT);
                OnClearAgentFromCardReader();
            }
        }


        private void OnClearAgentFromCardReader() {
            UcAgentCdVMCardReader = null;
        }

        private void OnRedirectCounterRolling() {
            if (UcAgentCdVMCardReader != null) {
                ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.COUNTERROLLING, bAgentCodeIn = UcAgentCdVMCardReader.wAgentCodeIn, bData = UcAgentCdVMCardReader.wCardCode };
                CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.CounterRollingView", ViewModelCode.COUNTERROLLING, _param, _param.bActionType);
                //CreatePopup("RollsMary.Rolling.dll", "RollsMary.Rolling.View.CounterRollingView", ViewModelCode.COUNTERROLLING.ToString(), _param, true, _param.bActionType);
                OnClearAgentFromCardReader();
            }
        }

        private void CashTransferRefundTimer_Tick(object sender, EventArgs e) {
            if (CashTransferRefundCnt > 0) {
                if (Colors.Red.Equals(CashTransferRefundBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    CashTransferRefundBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    CashTransferRefundBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                CashTransferRefundBtnBackgroundColor = new SolidColorBrush(color);
                CashTransferRefundBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void AgentApplicationTimer_Tick(object sender, EventArgs e) {
            if (AgentApplicationCnt > 0) {
                if (Colors.Red.Equals(AgentApplicationBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    AgentApplicationBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    AgentApplicationBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                AgentApplicationBtnBackgroundColor = new SolidColorBrush(color);
                AgentApplicationBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void PitTimer_Tick(object sender, EventArgs e) {
            if (PitCnt > 0) {
                if (Colors.Red.Equals(PitBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    PitBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    PitBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                PitBtnBackgroundColor = new SolidColorBrush(color);
                PitBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void CFAPPTimer_Tick(object sender, EventArgs e) {
            if (CFAPPCnt > 0) {
                if (Colors.Red.Equals(CFAPPBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    CFAPPBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    CFAPPBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                CFAPPBtnBackgroundColor = new SolidColorBrush(color);
                CFAPPBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void IRAPPTimer_Tick(object sender, EventArgs e) {
            if (IRAPPCnt > 0) {
                if (Colors.Red.Equals(IRAPPBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    IRAPPBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    IRAPPBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                IRAPPBtnBackgroundColor = new SolidColorBrush(color);
                IRAPPBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void ExchangeTimer_Tick(object sender, EventArgs e) {
            if (ExchangeCnt > 0) {
                if (Colors.Red.Equals(ExchangeBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    ExchangeBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    ExchangeBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                ExchangeBtnBackgroundColor = new SolidColorBrush(color);
                ExchangeBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        private void TelbTimer_Tick(object sender, EventArgs e) {
            if (TeleBCnt > 0) {
                if (Colors.Red.Equals(TelebetBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    TelebetBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    TelebetBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                TelebetBtnBackgroundColor = new SolidColorBrush(color);
                TelebetBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (SCMv3TelbApprovalDtlCnt > 0) {
                if (Colors.Red.Equals(SCMv3TelbApprovalDtlBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    SCMv3TelbApprovalDtlBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    SCMv3TelbApprovalDtlBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                SCMv3TelbApprovalDtlBtnBackgroundColor = new SolidColorBrush(color);
                SCMv3TelbApprovalDtlBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (SCMv3TelebTranLstCnt > 0) {
                if (Colors.Red.Equals(SCMv3TelebTranLstBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    SCMv3TelebTranLstBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    SCMv3TelebTranLstBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                SCMv3TelebTranLstBtnBackgroundColor = new SolidColorBrush(color);
                SCMv3TelebTranLstBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (TelbV2Cnt > 0) {
                if (Colors.Red.Equals(TelebetV2BtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    TelebetV2BtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    TelebetV2BtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                TelebetV2BtnBackgroundColor = new SolidColorBrush(color);
                TelebetV2BtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (CustExtRollCnt > 0) {
                if (Colors.Red.Equals(CustExtRollBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    CustExtRollBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    CustExtRollBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                CustExtRollBtnBackgroundColor = new SolidColorBrush(color);
                CustExtRollBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (DeptNotificationCnt > 0) {
                if (Colors.Red.Equals(DeptNotificationBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    DeptNotificationBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    DeptNotificationBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                DeptNotificationBtnBackgroundColor = new SolidColorBrush(color);
                DeptNotificationBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (PokerTranCentreCnt > 0) {
                if (Colors.Red.Equals(PokerTranCentreBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    PokerTranCentreBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    PokerTranCentreBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                PokerTranCentreBtnBackgroundColor = new SolidColorBrush(color);
                PokerTranCentreBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            if (HoldChipTranCnt > 0) {
                if (Colors.Red.Equals(HoldChipTranBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    HoldChipTranBtnBackgroundColor = new SolidColorBrush(color);
                }
                else {
                    HoldChipTranBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            }
            else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                HoldChipTranBtnBackgroundColor = new SolidColorBrush(color);
                HoldChipTranBtnForegroundColor = new SolidColorBrush(Colors.White);
            }

            ReqBookingManagementBtnBackgroundColor = ReqBookingQty <= 0 ? "#545554" : (ReqBookingManagementBtnBackgroundColor == "#545554" ? "#FF0000" : "#545554");
        }

        private async void SetDICJ() {
            if (LoginInfo.wIsDICJ) {
                await Task.Delay(1000);
                SysInfo.CurrencyList.RemoveAll(q => q.wCurrCode != "HKD");
                SysInfo.CurrencyList_All.RemoveAll(q => q.wCurrCode != "HKD");
                SysInfo.UcCompany.RemoveAll(q => q.wCompNo == 95 || q.wLocation != "macau");
                SysInfo.UcCompany.Where(q => q.wCompNo != 0).Select(q => { q.wCurrCodeAvailable = "HKD"; return q; }).ToList();
                SysInfo.vwCountry.RemoveAll(q => q.wLocation != "macau");
                SysInfo.RollCombo.RemoveAll(q => q.wCurrCode != "HKD");
                SysInfo.mLookup.RemoveAll(q => q.wType == "MCHIP" && q.wCode != "HKD");
            }
        }

        #endregion private functions

        #region Commands Binding

        public ICommand CoreResetCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableResetCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ResetCommand);
                }
                return null;
            }
        }

        public ICommand CoreSearchCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSearchCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SearchCommand);
                }
                return null;
            }
        }

        public ICommand CoreAddCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableAddCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.AddCommand);
                }
                return null;
            }
        }

        public ICommand CoreSaveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSaveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SaveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSavePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSavePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SavePrintCommand);
                }
                return null;
            }
        }

        public ICommand CoreDelCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableDelCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.DelCommand);
                }
                return null;
            }
        }

        public ICommand CorePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnablePrintCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PrintCommand);
                }
                return null;
            }
        }

        public ICommand CorePreviewCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnablePreviewCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.PreviewCommand);
                }
                return null;
            }
        }

        public ICommand CoreExportCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableExportCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ExportCommand);
                }
                return null;
            }
        }

        public ICommand CoreApproveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableApproveCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.ApproveCommand);
                }
                return null;
            }
        }

        public ICommand CoreSMSCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null && IsEnableSMSCommand) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.SMSCommand);
                }
                return null;
            }
        }

        public ICommand CoreExt1Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext1Command);
                }
                return null;
            }
        }

        public ICommand CoreExt2Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext2Command);
                }
                return null;
            }
        }

        public ICommand CoreExt3Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext3Command);
                }
                return null;
            }
        }

        public ICommand CoreExt4Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext4Command);
                }
                return null;
            }
        }

        public ICommand CoreExt5Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.Ext5Command);
                }
                return null;
            }
        }

        public ICommand CoreCloseCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).Binding_RelayCommand(CommandLst.CloseCommand);
                }
                return null;
            }
        }

        private ICommand _RemoteRollingCommand;

        public ICommand RemoteRollingCommand {
            get {
                if (_RemoteRollingCommand == null) {
                    _RemoteRollingCommand = new RelayCommand(OnRemoteRollingCommand);
                }
                return _RemoteRollingCommand;
            }
        }

        private ICommand _ChgCompCommand;

        public ICommand ChgCompCommand {
            get {
                if (_ChgCompCommand == null) {
                    _ChgCompCommand = new RelayCommand(OnChgCompCommand);
                }
                return _ChgCompCommand;
            }
        }

        private ICommand _CustExtRollCommand;

        public ICommand CustExtRollCommand {
            get {
                if (_CustExtRollCommand == null) {
                    _CustExtRollCommand = new RelayCommand(OnCustExtRollCommand);
                }
                return _CustExtRollCommand;
            }
        }

        private ICommand _TelbDetailCommand;

        public ICommand TelbDetailCommand {
            get {
                if (_TelbDetailCommand == null) {
                    _TelbDetailCommand = new RelayCommand(OnTelbDetailCommand);
                }
                return _TelbDetailCommand;
            }
        }

        private ICommand _SCMv3TelbApprovalDtlCommand;

        public ICommand SCMv3TelbApprovalDtlCommand {
            get {
                if (_SCMv3TelbApprovalDtlCommand == null) {
                    _SCMv3TelbApprovalDtlCommand = new RelayCommand(OnSCMv3TelbApprovalDtlCommand);
                }
                return _SCMv3TelbApprovalDtlCommand;
            }
        }

        private ICommand _SCMv3TelebTranLstCommand;

        public ICommand SCMv3TelebTranLstCommand {
            get {
                if (_SCMv3TelebTranLstCommand == null) {
                    _SCMv3TelebTranLstCommand = new RelayCommand(OnSCMv3TelebTranLstCommand);
                }
                return _SCMv3TelebTranLstCommand;
            }
        }

        private ICommand _TelbV2Command;

        public ICommand TelbV2Command {
            get {
                if (_TelbV2Command == null) {
                    _TelbV2Command = new RelayCommand(OnTelbV2Command);
                }
                return _TelbV2Command;
            }
        }

        private ICommand _CashTransferRefundCommand;

        public ICommand CashTransferRefundCommand {
            get {
                if (_CashTransferRefundCommand == null) {
                    _CashTransferRefundCommand = new RelayCommand(OnCashTransferRefundCommand);
                }
                return _CashTransferRefundCommand;
            }
        }

        private ICommand _AgentApplicationCommand;

        public ICommand AgentApplicationCommand {
            get {
                if (_AgentApplicationCommand == null) {
                    _AgentApplicationCommand = new RelayCommand(OnAgentApplicationCommand);
                }
                return _AgentApplicationCommand;
            }
        }

        private ICommand _PitCommand;

        public ICommand PitCommand {
            get {
                if (_PitCommand == null) {
                    _PitCommand = new RelayCommand(OnPitCommand);
                }
                return _PitCommand;
            }
        }

        private ICommand _CFAPPCommand;

        public ICommand CFAPPCommand {
            get {
                if (_CFAPPCommand == null) {
                    _CFAPPCommand = new RelayCommand(OnCFAPPCommand);
                }
                return _CFAPPCommand;
            }
        }

        private ICommand _IRAPPCommand;

        public ICommand IRAPPCommand {
            get {
                if (_IRAPPCommand == null) {
                    _IRAPPCommand = new RelayCommand(OnIRAPPCommand);
                }
                return _IRAPPCommand;
            }
        }

        private ICommand _RemittanceCommand;

        public ICommand RemittanceCommand {
            get {
                if (_RemittanceCommand == null) {
                    _RemittanceCommand = new RelayCommand(OnRemittanceCommand);
                }
                return _RemittanceCommand;
            }
        }

        private ICommand _PokerTranCentreCommand;

        public ICommand PokerTranCentreCommand {
            get {
                if (_PokerTranCentreCommand == null) {
                    _PokerTranCentreCommand = new RelayCommand(OnPokerTranCentreCommand);
                }
                return _PokerTranCentreCommand;
            }
        }

        private ICommand _HoldChipTranCommand;

        public ICommand HoldChipTranCommand {
            get {
                if (_HoldChipTranCommand == null) {
                    _HoldChipTranCommand = new RelayCommand(OnHoldChipTranCommand);
                }
                return _HoldChipTranCommand;
            }
        }

        private ICommand _PokerAgentRollLstCommand;

        public ICommand PokerAgentRollLstCommand {
            get {
                if (_PokerAgentRollLstCommand == null) {
                    _PokerAgentRollLstCommand = new RelayCommand(OnPokerAgentRollLstCommand);
                }
                return _PokerAgentRollLstCommand;
            }
        }
        //private ICommand __telExtAgentCommand;

        //public ICommand TelExtAgentCommand {
        //    get {
        //        if (__telExtAgentCommand == null) {
        //            __telExtAgentCommand = new RelayCommand(OnTelExtAgentCommand);
        //        }
        //        return __telExtAgentCommand;
        //    }
        //}

        private ICommand _CounterBalCommand;

        public ICommand CounterBalCommand {
            get {
                if (_CounterBalCommand == null) {
                    _CounterBalCommand = new RelayCommand(OnCounterBalCommand);
                }
                return _CounterBalCommand;
            }
        }

        private ICommand _UserEditCommand;

        public ICommand UserEditCommand {
            get {
                if (_UserEditCommand == null) {
                    _UserEditCommand = new RelayCommand(OnUserEditCommand);
                }
                return _UserEditCommand;
            }
        }

        private ICommand _ExitCommand;

        public ICommand ExitCommand {
            get {
                if (_ExitCommand == null) {
                    _ExitCommand = new RelayCommand(OnExitCommand);
                }
                return _ExitCommand;
            }
        }

        private ICommand _RptLangCommand;

        public ICommand RptLangCommand {
            get {
                return _RptLangCommand ?? new RelayCommand<object>(OnRptLangCommand);
            }
        }

        private ICommand _DeptNotificationDetailCommand;

        public ICommand DeptNotificationDetailCommand {
            get {
                if (_DeptNotificationDetailCommand == null) {
                    _DeptNotificationDetailCommand = new RelayCommand(OnDeptNotificationDetailCommand);
                }
                return _DeptNotificationDetailCommand;
            }
        }


        public RelayCommand StartTrace { get; set; }

        public RelayCommand EndTrace { get; set; }


        public RelayCommand ShowDevCommand { get; set; }
        public RelayCommand ShowIVRCommand { get; set; }

        public bool IsEnableResetCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ResetCommand);
                }
                return false;
            }
        }

        public bool IsEnableSearchCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SearchCommand);
                }
                return false;
            }
        }

        public bool IsEnableAddCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.AddCommand);
                }
                return false;
            }
        }

        public bool IsEnableSaveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SaveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSavePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SavePrintCommand);
                }
                return false;
            }
        }

        public bool IsEnableDelCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.DelCommand);
                }
                return false;
            }
        }

        public bool IsEnablePrintCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PrintCommand);
                }
                return false;
            }
        }

        public bool IsEnablePreviewCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.PreviewCommand);
                }
                return false;
            }
        }

        public bool IsEnableExportCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ExportCommand);
                }
                return false;
            }
        }

        public bool IsEnableApproveCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.ApproveCommand);
                }
                return false;
            }
        }

        public bool IsEnableSMSCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.SMSCommand);
                }
                return false;
            }
        }

        public bool IsEnableExt1Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext1Command);
                }
                return false;
            }
        }

        public bool IsEnableExt2Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext2Command);
                }
                return false;
            }
        }

        public bool IsEnableExt3Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext3Command);
                }
                return false;
            }
        }

        public bool IsEnableExt4Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableExt5Command {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.Ext4Command);
                }
                return false;
            }
        }

        public bool IsEnableCloseCommand {
            get {
                if (CurrentView != null && CurrentView.DataContext != null) {
                    return ((ViewModelBase)CurrentView.DataContext).CheckCommand_Enable(CommandLst.CloseCommand);
                }
                return false;
            }
        }

        public ImageSource CoreExt1Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt1 : null; } }
        public ImageSource CoreExt2Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt2 : null; } }
        public ImageSource CoreExt3Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt3 : null; } }
        public ImageSource CoreExt4Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt4 : null; } }
        public ImageSource CoreExt5Source { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).ImageSourceExt5 : null; } }

        public string CoreLabelExt1 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt1 : ""; } }
        public string CoreLabelExt2 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt2 : ""; } }
        public string CoreLabelExt3 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt3 : ""; } }
        public string CoreLabelExt4 { get { return CurrentView != null && CurrentView.DataContext != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt4 : ""; } }
        public string CoreLabelExt5 { get { return CurrentView != null ? ((ViewModelBase)CurrentView.DataContext).LabelExt5 : ""; } }

        public Visibility VisExt1 { get { return CoreLabelExt1 == "" ? Visibility.Collapsed : Visibility.Visible; } }
        public Visibility VisExt2 { get { return CoreLabelExt2 == "" ? Visibility.Collapsed : Visibility.Visible; } }
        public Visibility VisExt3 { get { return CoreLabelExt3 == "" ? Visibility.Collapsed : Visibility.Visible; } }
        public Visibility VisExt4 { get { return CoreLabelExt4 == "" ? Visibility.Collapsed : Visibility.Visible; } }
        public Visibility VisExt5 { get { return CoreLabelExt5 == "" ? Visibility.Collapsed : Visibility.Visible; } }

        private string _wUserId;
        public string wUserId { get { return _wUserId; } set { Set(() => wUserId, ref _wUserId, value); } }

        //private List<GetAgentByTelNoResult> __telExtAgentList = new List<GetAgentByTelNoResult>();
        //public List<GetAgentByTelNoResult> TelExtAgentList { get { return __telExtAgentList; } set { __telExtAgentList = value; } }

        //private string __telExtAgentCodeIn = "";
        //public string TelExtAgentCodeIn { get { return __telExtAgentCodeIn; } set { Set(() => TelExtAgentCodeIn, ref __telExtAgentCodeIn, value); } }

        //private string __telExtAgentName = "";
        //public string TelExtDisplayStr { get { return __telExtAgentName; } set { Set(() => TelExtDisplayStr, ref __telExtAgentName, value); } }

        private bool __showApproval = true;
        public bool ShowApproval {
            get {
                return LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "SUNERP_APPROVAL" && q.wActionType == "NOTIFICATION").Any() &&
                    ((LoginInfo.wDept.Equals(DeptCode.CAGE.ToString()) && (SysInfo.mSysTable?.Any(r => CAGE_COMP_NO_SYS_ITEM_CODE.Equals(r.wItemCode) && LoginInfo.wCompNo == r.wCompNo && r.wValue.Equals("Y")) ?? false)) || LoginInfo.wDept.Equals(DeptCode.MEMBER.ToString()) ||
                LoginInfo.wDept.Equals(DeptCode.CENTRALCREDIT.ToString()) || LoginInfo.wDept.Equals(DeptCode.ACCOUNT.ToString()));
            }
            set {
                Set(() => ShowApproval, ref __showApproval, value);
            }
        }


        private bool __showTelbDet;

        public bool ShowTelbDet {
            get {
                return __showTelbDet && LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "CUSTOMERTELBLST" && q.wActionType != "MENU").Any() && !(SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y");
            }
            set {
                Set(() => ShowTelbDet, ref __showTelbDet, value);
            }
        }

        private bool __showSCMv3Telebet;
        public bool ShowSCMv3Telebet {
            get {
                return __showSCMv3Telebet && LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "CUSTOMERTELBLST" && q.wActionType != "MENU").Any() && SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y";
            }
            set {
                Set(() => ShowSCMv3Telebet, ref __showSCMv3Telebet, value);
            }
        }

        private bool __showBtnTelbV2;
        public bool ShowBtnTelbV2 {
            get {
                return __showBtnTelbV2 && LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "CUSTOMERTELBLST" && q.wActionType != "MENU").Any() && !(SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y");
            }
            set {
                Set(() => ShowBtnTelbV2, ref __showBtnTelbV2, value);
            }
        }

        private bool __showPokerTranCentre = true;
        public bool ShowPokerTranCentre {
            get {
                return __showPokerTranCentre;
            }
            set {
                Set(() => ShowPokerTranCentre, ref __showPokerTranCentre, value);
            }
        }

        private bool __showHoldChipTran = true;
        public bool ShowHoldChipTran {
            get {
                return __showHoldChipTran;
            }
            set {
                Set(() => ShowHoldChipTran, ref __showHoldChipTran, value);
            }
        }

        private bool __showPokerAgentRollLst = true;
        public bool ShowPokerAgentRollLst {
            get {
                return __showPokerAgentRollLst;
            }
            set {
                Set(() => ShowPokerAgentRollLst, ref __showPokerAgentRollLst, value);
            }
        }

        private int __deptNotificationCnt = 0;

        public int DeptNotificationCnt {
            get { return __deptNotificationCnt; }
            set { Set(() => DeptNotificationCnt, ref __deptNotificationCnt, value); RaisePropertyChanged("DeptNotificationCnt"); }
        }

        private bool __showDeptNotification = true;

        public bool ShowDeptNotification {
            get {
                return __showDeptNotification;
            }
            set { Set(() => ShowDeptNotification, ref __showDeptNotification, value); }
        }

        private List<GetDeptNoticficationListResult> __deptNoticficationList = new List<GetDeptNoticficationListResult>();
        public List<GetDeptNoticficationListResult> DeptNoticficationList { get { return __deptNoticficationList; } set { __deptNoticficationList = value; } }

        private void SetCommand_Enable() {
            Messenger.Default.Register<BtnEnableMessage>(this, m => {
                RaisePropertyChanged(m.pbutton);
            });
        }

        private void OnChgCompCommand() {
            var mb = new ModelBase() { };
            CreatePopup(typeof(ChangeCompView), "CHANGECOMPVIEW", mb);
        }

        private void OnCustExtRollCommand() {
            CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.CustExternalRollApprovalView", ViewModelCode.CUSTEXTERNALROLLAPPROVAL, new ModelBase() { bRefNo = "CAGE" });//這裡的bRefNo當pOperateType用
        }

        private void OnTelbDetailCommand() {
            CreatePage("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.TelbApprovalDtlView", ViewModelCode.TELBAPPROVALDTL, new ModelBase() { bRefNo = "CAGE" });//這裡的bRefNo當pOperateType用
        }

        private void OnSCMv3TelbApprovalDtlCommand() {
            CreatePage("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.SCMv3TelbApprovalDtlView", ViewModelCode.SCMV3TELBAPPROVALDTL, new ModelBase() { bRefNo = "CAGE" });//這裡的bRefNo當pOperateType用
        }

        private void OnSCMv3TelebTranLstCommand() {
            CreatePage("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.SCMv3TelbTranLstView", ViewModelCode.SCMV3TELBTRANLST, new ModelBase() { bRefNo = "MAINPAGE" });
        }

        private void OnTelbV2Command() {
            CreatePage("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.TelbTranLstView", ViewModelCode.TELEBETTRANLST, new ModelBase() { bRefNo = "MAINPAGE" });
        }

        private void OnPokerTranCentreCommand() {
            CreatePage("RollsMary.Poker.dll", "RollsMary.Poker.View.PokerApproveLstView", ViewModelCode.POKERAPPROVELST, new ModelBase() { });
        }

        private void OnHoldChipTranCommand() {
            CreatePage("RollsMary.Store.dll", "RollsMary.Store.View.AgentProfileHoldChipTranLstView", ViewModelCode.AGENTPROFILEHOLDCHIPTRANLST, new ModelBase() { });
        }

        private void OnPokerAgentRollLstCommand() {
            CreatePage("RollsMary.Poker.dll", "RollsMary.Poker.View.PokerAgentRollLstView", ViewModelCode.POKERAGENTROLLLST, new ModelBase() { });
        }

        private void OnCashTransferRefundCommand() {
            CreatePage("CRM.Booking.dll", "CRM.Booking.View.CashTransferRefundLstView", ViewModelCode.CASHTRANSFERLST, new ModelBase() { });
        }

        private void OnAgentApplicationCommand() {
            List<SubRecType> selectedSubRecTypes;
            if (LoginInfo.wDept.Equals(DeptCode.CAGE.ToString()) && (SysInfo.mSysTable?.Any(r => CAGE_COMP_NO_SYS_ITEM_CODE.Equals(r.wItemCode) && LoginInfo.wCompNo == r.wCompNo && r.wValue.Equals("Y")) ?? false)) {
                selectedSubRecTypes = VALID_CAGE_SUB_REC_TYPE_LIST;
            }
            else if (LoginInfo.wDept.Equals(DeptCode.MEMBER.ToString())) {
                selectedSubRecTypes = VALID_MEMBER_SUB_REC_TYPE_LIST;
            }
            else if (LoginInfo.wDept.Equals(DeptCode.CENTRALCREDIT.ToString())) {
                selectedSubRecTypes = VALID_CENTRALCREDIT_SUB_REC_TYPE_LIST;
            }
            else if (LoginInfo.wDept.Equals(DeptCode.ACCOUNT.ToString())) {
                selectedSubRecTypes = VALID_ACCOUNT_SUB_REC_TYPE_LIST;
            }
            else {
                selectedSubRecTypes = new List<SubRecType>();
            }
            ApprovalFilterModel _filter = new ApprovalFilterModel {
                recStatusKeys = new List<string> { AgentApplicationStatus.APPROVED.ToString(), AgentApplicationStatus.DEPTFELLOW.ToString() },
                actionCode = "NOTIFICATION",
                subRecTypes = selectedSubRecTypes.Select(r => r.ToString()).ToList()
            };
            CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.ApprovalCefView", ViewModelCode.SUNERP_APPROVAL, new ModelBase() { bData = _filter }, ActionType.NAVIGATE);
        }

        private void OnPitCommand() {
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.PitRequestLstView", ViewModelCode.PITREQUESTLST, new ModelBase() { bFunctionCd = qrCodeRequestFnCode, bType = requestType });
            requestType = "";
            qrCodeRequestFnCode = "";
        }

        private void OnCFAPPCommand() {
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.AgentApplicationTokenView", ViewModelCode.SUNERP_AGENTAPPLICATIONTOKEN, new ModelBase() { });
        }

        private void OnIRAPPCommand() {
            CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.InstantRebateApplTokenCefView", ViewModelCode.SUNERP_INSREBATEAPPLICATIONTOKEN, new ModelBase() { });
        }

        private void OnRemittanceCommand() {
            CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.RemittanceTranExchangeView", ViewModelCode.REMITTANCETRANLST, new ModelBase() { });
            //CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.RemittanceTranExchangeView", ViewModelCode.REMITTANCEEXCHANGE, new ModelBase() { });
        }

        //private void OnTelExtAgentCommand() {
        //    if (TelExtAgentList.Count() > 0) {
        //        CreatePopup(typeof(TelExtView), "", new ModelBase() { bData = TelExtAgentList }, true);
        //    }

        //    TelExtAgentList = new List<GetAgentByTelNoResult>();
        //    TelExtDisplayStr = "";
        //}

        private void OnCounterBalCommand() {
            CreatePage("RollsMary.Rolling.dll", "RollsMary.Rolling.View.CounterBalView", ViewModelCode.COUNTERBAL, new ModelBase() { bAgentCodeIn = CompNameStr, bRefNo = CompCurrencyStr });//這裡的bAgentCodeIn暫時當公司名稱用，bRefNo當籌碼代號用
        }

        private void OnReqBookingManagementCommand() {
            CreatePage("CRM.Booking.dll", "CRM.Booking.View.ReqBookingManagementView", ViewModelCode.REQBOOKINGMANAGEMENT, new ModelBase() { });
        }

        private void OnUserEditCommand() {
            CreatePopup(typeof(ProfileView),
                "",
                new ModelBase() { bFunctionCd = ViewModelCode.PROFILE },
                true,
                ActionType.EDIT,
                true
                );
        }

        private void OnExitCommand() {
            if (__currentView != null && __currentView.DataContext != null) {
                if (__currentView.DataContext != null) {
                    if (((ViewModelBase)__currentView.DataContext).FunctionCd != ViewModelCode.COUNTERROLLING) {
                        ((ViewModelBase)__currentView.DataContext).Cleanup();
                    }
                }
            }

            LoginInfo.wIsCounter = false;

            SysInfo.IsCloseAndReLogin = true;
            ViewModelLocator.ResetLogin();
            Login _log = new Login();
            Window win = Application.Current.MainWindow;
            App.Current.MainWindow = _log;
            LoginViewModel context = ViewModelLocator.Login;
            _log.DataContext = context;
            _log.Show();
            win.Close();
        }

        private void OnRptLangCommand(object rptLang) {
            LoginInfo.wPrintoutLang = rptLang as string;
        }

        /// <summary>
        /// Function for Rebinding everything.
        /// </summary>
        public void ReBindingView() {
            //RaisePropertyChanged(""));
            RaisePropertyChanged("CoreResetCommand");
            RaisePropertyChanged("CoreSearchCommand");
            RaisePropertyChanged("CoreAddCommand");
            RaisePropertyChanged("CoreSaveCommand");
            RaisePropertyChanged("CoreSavePrintCommand");
            RaisePropertyChanged("CoreDelCommand");
            RaisePropertyChanged("CorePrintCommand");
            RaisePropertyChanged("CorePreviewCommand");
            RaisePropertyChanged("CoreExportCommand");
            RaisePropertyChanged("CoreApproveCommand");
            RaisePropertyChanged("CoreSMSCommand");
            RaisePropertyChanged("CoreExt1Command");
            RaisePropertyChanged("CoreExt2Command");
            RaisePropertyChanged("CoreExt3Command");
            RaisePropertyChanged("CoreExt4Command");
            RaisePropertyChanged("CoreExt5Command");
            RaisePropertyChanged("CoreCloseCommand");

            RaisePropertyChanged("IsEnableResetCommand");
            RaisePropertyChanged("IsEnableSearchCommand");
            RaisePropertyChanged("IsEnableAddCommand");
            RaisePropertyChanged("IsEnableSaveCommand");
            RaisePropertyChanged("IsEnableSavePrintCommand");
            RaisePropertyChanged("IsEnableDelCommand");
            RaisePropertyChanged("IsEnablePrintCommand");
            RaisePropertyChanged("IsEnablePreviewCommand");
            RaisePropertyChanged("IsEnableExportCommand");
            RaisePropertyChanged("IsEnableApproveCommand");
            RaisePropertyChanged("IsEnableSMSCommand");
            RaisePropertyChanged("IsEnableExt1Command");
            RaisePropertyChanged("IsEnableExt2Command");
            RaisePropertyChanged("IsEnableExt3Command");
            RaisePropertyChanged("IsEnableExt4Command");
            RaisePropertyChanged("IsEnableExt5Command");
            RaisePropertyChanged("IsEnableCloseCommand");

            RaisePropertyChanged("CoreExt1Source");
            RaisePropertyChanged("CoreExt2Source");
            RaisePropertyChanged("CoreExt3Source");
            RaisePropertyChanged("CoreExt4Source");
            RaisePropertyChanged("CoreExt5Source");

            RaisePropertyChanged("CoreLabelExt1");
            RaisePropertyChanged("CoreLabelExt2");
            RaisePropertyChanged("CoreLabelExt3");
            RaisePropertyChanged("CoreLabelExt4");
            RaisePropertyChanged("CoreLabelExt5");

            RaisePropertyChanged("VisExt1");
            RaisePropertyChanged("VisExt2");
            RaisePropertyChanged("VisExt3");
            RaisePropertyChanged("VisExt4");
            RaisePropertyChanged("VisExt5");
            RaisePropertyChanged("IsSearchBookingShow");
        }

        private void OnDeptNotificationDetailCommand() {
            //CreatePopup("RollsMary.Core.dll", "RollsMary.Core.View.DeptNotificationLstView", "DEPTNOTIFICATIONLST", new ModelBase {  }, true, ActionType.NONE, true);
            CreatePopup(typeof(Core.View.DeptNotificationLstView), "", new ModelBase() { }, true);
        }

        #endregion Commands Binding

        #region 訂務需求
        private string __showReqBookingManagementBtn;
        public string ShowReqBookingManagementBtn {
            get {
                if (string.IsNullOrWhiteSpace(__showReqBookingManagementBtn)) {
                    __showReqBookingManagementBtn = LoginInfo.RoleFunctionList?.Count(item => item.wFunctionCd == "REQBOOKING" && item.wActionType == "CSROOM" && item.wStatus == 'A') > 0 ? "Y" : "N";
                }
                return __showReqBookingManagementBtn;
            }
        }

        private string __reqBookingManagementBtnBackgroundColor = "#545554";
        public string ReqBookingManagementBtnBackgroundColor {
            get { return __reqBookingManagementBtnBackgroundColor; }
            set { Set(() => ReqBookingManagementBtnBackgroundColor, ref __reqBookingManagementBtnBackgroundColor, value); }
        }

        private string __reqBookingManagementBtnForegroundColor = "#FFFFFF";
        public string ReqBookingManagementBtnForegroundColor {
            get { return __reqBookingManagementBtnForegroundColor; }
            set { Set(() => ReqBookingManagementBtnForegroundColor, ref __reqBookingManagementBtnForegroundColor, value); }
        }

        private int __reqBookingQty;
        public int ReqBookingQty {
            get { return __reqBookingQty; }
            set { Set(() => ReqBookingQty, ref __reqBookingQty, value); }
        }

        private ICommand __reqBookingManagementCommand;
        public ICommand ReqBookingManagementCommand {
            get { return __reqBookingManagementCommand ?? (__reqBookingManagementCommand = new RelayCommand(OnReqBookingManagementCommand)); }
        }

        private async void GetCRMReqBookingQty() {
            try {
                if (this.ShowReqBookingManagementBtn == "Y" && LoginInfo.wUserRid > 0) {
                    var _rt = new GetCRMReqBookingQtyRt() {
                        pUserRid = LoginInfo.wUserRid.Value,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var _rp = await Task.Run(() => __repository.GetCRMReqBookingQty(_rt));
                    if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                        this.ReqBookingQty = _rp.wLst[0].wProgressQty;
                    }
                }
            }
            catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void OnUpdateReqBookingQtyMessage(UpdateReqBookingQtyMessage pMessage) {
            if (pMessage?.wUserRid == LoginInfo.wUserRid) {
                this.ReqBookingQty = pMessage.wProgressQty;
            }
        }


        #endregion
        #region slow down
        private void OnCheckTokenExpireMessage(ProcessTokenMessage pMessage) {
            //Task.Factory.StartNew(async () => {
            var msgContent = "";
            if (pMessage.IsDue) {
                msgContent = Lang.txtSystem + Lang.global_txtExpired + "\r\n" + string.Format(Lang.txtOSDayPassExpired, Math.Abs(pMessage.ExpireDays));
            }
            else {
                msgContent = Lang.txtSystem + Lang.txtComingExpire + "\r\n" + Lang.txtExpireTo + pMessage.ExpireDate;
            }
            //var dailogType = DialogType.Caution;
            //var ts = TimeSpan.FromSeconds(20);
            //await Task.Delay(20 * 1000);
            //ShowMessage(dailogType, string.Format("{0}-{1}", nameof(MainViewModel), msgContent));
            //});
        }
        #endregion

    }
}
