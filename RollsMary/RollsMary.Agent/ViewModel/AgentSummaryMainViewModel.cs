using GalaSoft.MvvmLight.CommandWpf;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.ViewModel.CRMDashboard;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Agent.ViewModel {
    public class AgentSummaryMainViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (__agentSummaryView != null) {
                ((AgentSummaryViewModel)(__agentSummaryView.DataContext)).Cleanup();
                AgentSummaryView = null;
            }
            if (__CRMDashboardView != null) {
                ((CRMDashboardViewModel)(__CRMDashboardView.DataContext)).Cleanup();
                CRMDashboardView = null;
            }
            if (__agentSummary_DICJView != null) {
                ((AgentSummary_DICJViewModel)(__agentSummary_DICJView.DataContext)).Cleanup();
                AgentSummary_DICJView = null;
            }
            //if (_AgentSummaryViewModel != null) {
            //    _AgentSummaryViewModel.Cleanup();
            //    _AgentSummaryViewModel = null;
            //}
            //if (_CRMDashboardViewModel != null) {
            //    _CRMDashboardViewModel.Cleanup();
            //    _CRMDashboardViewModel = null;
            //}
            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentSummaryMainViewModel>(TypeKey);
            /************************************************/


            //Special for Agent Summary------------------------------------------------------
            Messenger.Default.Send(new RemoveDynamicTypeMessage() { pTypeKey = TypeKey });
            //---------------------------------------------------------------------------------
        }

        #region private properties

        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;

        private bool __crmBarV2_OnOff = true;

        private Base.View.BaseCore __currentView = null;
        private View.AgentSummaryView __agentSummaryView = null;
        private View.CRMDashboardView __CRMDashboardView = null;
        private View.AgentSummary_DICJView __agentSummary_DICJView = null;

        #endregion
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENT_SUMMARY;
            base.TitleName = Lang.global_txtAgentSummary;

            __crmBarV2_OnOff = (SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y";

            base.Set_ViewModel();
        }

        public AgentSummaryMainViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
            TopBarClickCommand = new RelayCommand(OnTopBarClickCommand);
            SwitchPageCommand = new RelayCommand(OnSwitchPageCommand);

            DefaultExpandCRMBar = !Check_RoleFunction("VIEW", "CRMDASH_DEFAULTEXPANDBAR");

        }

        #region commands
        public RelayCommand RightBarClickCommand { get; private set; }
        public RelayCommand TopBarClickCommand { get; private set; }
        public RelayCommand SwitchPageCommand { get; private set; }

        #endregion

        #region getters and setters
        private string __AgentCode;
        public string AgentCode { get { return __AgentCode; } set { Set(() => AgentCode, ref __AgentCode, value); } }

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMBar == true; } set { Set(() => ShowCRMBar, ref __showCRMBar, value); } }

        private bool __showCRMRightBar;
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); } }

        private bool __showCRMTopBar;
        public bool ShowCRMTopBar { get { return ShowCRMBar && __showCRMTopBar; } set { Set(() => ShowCRMTopBar, ref __showCRMTopBar, value); } }

        //CRM URL
        private bool __showCRMURLRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLRightBar { get { return ShowCRMURLBar && __showCRMURLRightBar; } set { Set(() => ShowCRMURLRightBar, ref __showCRMURLRightBar, value); } }

        private bool __showCRMURLTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLTopBar { get { return ShowCRMURLBar && __showCRMURLTopBar; } set { Set(() => ShowCRMURLTopBar, ref __showCRMURLTopBar, value); } }

        private bool __showCRMURLBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_SHOW_URL" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMURLBar == true && !LoginInfo.wIsDICJ; } }


        private string __CRM_RightBarURL;

        private bool __loadCRMAfterExpandRightBar = false;

        private bool __loadCRMAfterExpandTopBar = false;

        private static bool DefaultExpandCRMBar;

        public string CRM_RightBarURL {
            get { return __CRM_RightBarURL; }
            set { Set(() => CRM_RightBarURL, ref __CRM_RightBarURL, value); }
        }

        private string __CRM_TopBarURL;

        public string CRM_TopBarURL {
            get { return __CRM_TopBarURL; }
            set { Set(() => CRM_TopBarURL, ref __CRM_TopBarURL, value); }
        }

        private UcCRMTopBarViewModel _UcCRMTopBarVM;

        public UcCRMTopBarViewModel UcCRMTopBarVM {
            get {
                if (_UcCRMTopBarVM == null && __crmBarV2_OnOff) {
                    _UcCRMTopBarVM = new UcCRMTopBarViewModel();
                }
                return _UcCRMTopBarVM;
            }
        }

        private UcCRMRightBarViewModel _UcCRMRightBarVM;

        public UcCRMRightBarViewModel UcCRMRightBarVM {
            get {
                if (_UcCRMRightBarVM == null && __crmBarV2_OnOff) {
                    _UcCRMRightBarVM = new UcCRMRightBarViewModel();
                }
                return _UcCRMRightBarVM;
            }
        }

        public Base.View.BaseCore CurrentView {
            get { return __currentView; }
            private set {
                Set(() => CurrentView, ref __currentView, value);
            }
        }

        public View.AgentSummaryView AgentSummaryView {
            get {
                if (__agentSummaryView == null) {
                    __agentSummaryView = new View.AgentSummaryView();



                    if (__agentSummaryView.DataContext != null)
                        ((AgentSummaryViewModel)__agentSummaryView.DataContext).TypeKey = TypeKey;
                }

                return __agentSummaryView;
            }
            private set {
                Set(() => AgentSummaryView, ref __agentSummaryView, value);
            }
        }

        public AgentSummaryViewModel AgentSummaryViewModel {
            get {
                return (AgentSummaryViewModel)AgentSummaryView.DataContext;
                //if (_AgentSummaryViewModel == null) {
                //    _AgentSummaryViewModel = new AgentSummaryViewModel(__repository) { TypeKey = TypeKey };
                //}
                //return _AgentSummaryViewModel;
            }
        }

        public View.CRMDashboardView CRMDashboardView {
            get {
                if (__CRMDashboardView == null && VisSwitchPageBtn) {
                    __CRMDashboardView = new View.CRMDashboardView();

                    if (__CRMDashboardView.DataContext != null)
                        ((CRMDashboardViewModel)__CRMDashboardView.DataContext).TypeKey = TypeKey;
                }

                return __CRMDashboardView;
            }
            private set {
                Set(() => CRMDashboardView, ref __CRMDashboardView, value);
            }
        }

        //private CRMDashboardViewModel _CRMDashboardViewModel;
        public CRMDashboardViewModel CRMDashboardViewModel {
            get {
                if (!VisSwitchPageBtn)
                    return null;

                return (CRMDashboardViewModel)CRMDashboardView.DataContext;
            }
        }

        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();
        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            private set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }

        private bool __ShowCRMDashboard = false;
        public bool ShowCRMDashboard {
            get { return __ShowCRMDashboard; }
            set { Set(() => ShowCRMDashboard, ref __ShowCRMDashboard, value); }
        }


        private bool __ShowAgentSummary = true;
        public bool ShowAgentSummary {
            get { return __ShowAgentSummary; }
            set { Set(() => ShowAgentSummary, ref __ShowAgentSummary, value); }
        }

        private string __txtSwitchPageBtn;

        public string txtSwitchPageBtn {
            get { return __txtSwitchPageBtn; }
            set { Set(() => txtSwitchPageBtn, ref __txtSwitchPageBtn, value); }
        }
        private bool __IsLoadedCRM = false;

        public bool IsLoadedCRM {
            get { return __IsLoadedCRM; }
            set { Set(() => IsLoadedCRM, ref __IsLoadedCRM, value); }
        }

        private bool __IsLoadedSummary = false;
        public bool IsLoadedSummary {
            get { return __IsLoadedSummary; }
            set { Set(() => IsLoadedSummary, ref __IsLoadedSummary, value); }
        }


        private bool __VisSwitchPageBtn = false;
        public bool VisSwitchPageBtn {
            get { return __VisSwitchPageBtn && !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? ""); }
            set { Set(() => VisSwitchPageBtn, ref __VisSwitchPageBtn, value); }
        }

        public View.AgentSummary_DICJView AgentSummary_DICJView {
            get {
                if (__agentSummary_DICJView == null) {
                    __agentSummary_DICJView = new View.AgentSummary_DICJView();



                    if (__agentSummary_DICJView.DataContext != null)
                        ((AgentSummary_DICJViewModel)__agentSummary_DICJView.DataContext).TypeKey = TypeKey;
                }

                return __agentSummary_DICJView;
            }
            private set {
                Set(() => AgentSummary_DICJView, ref __agentSummary_DICJView, value);
            }
        }

        public AgentSummary_DICJViewModel AgentSummary_DICJViewModel {
            get {
                return (AgentSummary_DICJViewModel)AgentSummary_DICJView.DataContext;
            }
        }
        #endregion

        #region public functions
        public override void Preload() {
            bool _isCorrectParam = false;
            ShowCRMTopBar = false;
            ShowCRMRightBar = false;

            //DICJ
            if (LoginInfo.wIsDICJ) {
                ShowCRMBar = ShowCRMTopBar = ShowCRMRightBar = false;
                __crmBarV2_OnOff = false;
                DefaultExpandCRMBar = false;
            }

            if (ParamIn != null) {
                if (ParamIn.bRt is GetAgentSummaryRt) {
                    GetAgentSummaryRt = ParamIn.bRt as GetAgentSummaryRt;
                    _isCorrectParam = true;
                } else if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                    string _agentCodeIn = ParamIn.bAgentCodeIn;
                    if (GetAgentSummaryRt == null) {
                        GetAgentSummaryRt = new GetAgentSummaryRt();
                    }
                    GetAgentSummaryRt.pAgentCodeIn = _agentCodeIn;


                    _isCorrectParam = true;
                }
            }

            if (_isCorrectParam) {
                if (LoginInfo.wIsDICJ) {
                    AgentSummary_DICJViewModel.__PageAgentCodeIn = __PageAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                } else {
                    AgentSummaryViewModel.__PageAgentCodeIn = __PageAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                }
                if (CheckCRMBar_Special_Right(__PageAgentCodeIn)) {
                    ShowCRMTopBar = false;
                    ShowCRMRightBar = false;
                }
                Run_Base_Command(CommandLst.SearchCommand);
            }
            base.Preload();
        }

        public override void Run_SearchCommand() {


            GetAgentSummary_PermitRp _GetAgentSummary_PermitRp = __repository.GetAgentSummary_Permit(GetAgentSummaryRt.pAgentCodeIn, base.UpdateUserRid ?? LoginInfo.wUserRid ?? -9999999);

            if (_GetAgentSummary_PermitRp.wData != null) {
                if (_GetAgentSummary_PermitRp.wData.FirstOrDefault().wCode != 0) {
                    ShowMessage(DialogType.Information, _GetAgentSummary_PermitRp.wData.FirstOrDefault().wMsg);
                    ShowCRMBar = ShowCRMTopBar = ShowCRMRightBar = false;
                    ShowCRMTopBar = ShowCRMRightBar = (LoginInfo.wLineGrp == "" && DefaultExpandCRMBar);
                    return;
                } else {
                    if (!LoginInfo.wIsDICJ) {
                        if (!CheckCRMBar_Special_Right(__PageAgentCodeIn)) {
                            ShowCRMBar = ShowCRMTopBar = ShowCRMRightBar = true;
                            ShowCRMTopBar = ShowCRMRightBar = (LoginInfo.wLineGrp == "" && DefaultExpandCRMBar);
                        }
                    }
                    CheckAgentIsCreateQualified();
                    LoadAgentSummaryMain();
                }
            }
            ShowCRMTopBar = ShowCRMRightBar = false;

        }
        public override void Run_SaveCommand() {
            if (ShowAgentSummary && LoginInfo.wIsDICJ) {
                this.AgentSummary_DICJViewModel.BaseUpdateUserRID = base.UpdateUserRid ?? 0;
                this.AgentSummary_DICJViewModel.Run_SaveCommand();
            } else if (ShowAgentSummary) {
                this.AgentSummaryViewModel.BaseUpdateUserRID = base.UpdateUserRid ?? 0;
                this.AgentSummaryViewModel.Run_SaveCommand();
            }
        }

        public override void Run_CloseCommand() {

            if (AgentSummaryViewModel.AgentSummaryData.RowID != 0) {
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                base.Run_CloseCommand(PopupResultType.Error);
            }
        }
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            if (ShowAgentSummary && LoginInfo.wIsDICJ) {
                this.AgentSummary_DICJViewModel.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            } else if (ShowAgentSummary) {
                this.AgentSummaryViewModel.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            } else if (ShowCRMDashboard) {
                this.CRMDashboardViewModel.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private functions
        private void OnRightBarClickCommand() {


            if (CheckCRMBar_Special_Right(__PageAgentCodeIn)) {
                if (!ShowCRMRightBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMRIGHTBAR" }, "CRMBAR_SPECIAL_RIGHT");
                } else {
                    ShowCRMRightBar = !ShowCRMRightBar;
                }
            } else {
                if (!ShowCRMRightBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMRIGHTBAR" }, "CRMBAR_SCHEDULE");
                } else {
                    ShowCRMRightBar = !ShowCRMRightBar;
                }
            }

            if (__crmBarV2_OnOff && __loadCRMAfterExpandRightBar) {
                UcCRMRightBarVM.UpdatePageAgentCodeIn(__PageAgentCodeIn);
                UpdateCRMBarAuthorized();
                new Task(() => { UcCRMRightBarVM.LoadAgentCRMBar(GetAgentSummaryRt.pAgentCodeIn); }).Start();
                __loadCRMAfterExpandRightBar = false;
            }
        }

        private void OnTopBarClickCommand() {
            if (CheckCRMBar_Special_Right(__PageAgentCodeIn)) {
                if (!ShowCRMTopBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMTOPBAR" }, "CRMBAR_SPECIAL_RIGHT");
                } else {
                    ShowCRMTopBar = !ShowCRMTopBar;
                }
            } else {
                if (!ShowCRMTopBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMTOPBAR" }, "CRMBAR_SCHEDULE");
                } else {
                    ShowCRMTopBar = !ShowCRMTopBar;
                }


            }

            if (__crmBarV2_OnOff && __loadCRMAfterExpandRightBar) {
                UcCRMRightBarVM.UpdatePageAgentCodeIn(__PageAgentCodeIn);
                UpdateCRMBarAuthorized();
                new Task(() => { UcCRMTopBarVM.LoadAgentCRMBar(GetAgentSummaryRt.pAgentCodeIn); }).Start();
                __loadCRMAfterExpandTopBar = false;
            }
        }

        private void OnRightURLBarClickCommand() {
            ShowCRMURLRightBar = !ShowCRMURLRightBar;
        }

        private void OnTopBarURLClickCommand() {
            ShowCRMURLTopBar = !ShowCRMURLTopBar;
        }

        private void ReloadAgentSummaryHtml() {

            string _rightBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_RIGHT_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_rightBarURL)) {
                _rightBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_RightBarURL = _rightBarURL;
            }

            string _topBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_TOP_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_topBarURL)) {
                _topBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_TopBarURL = _topBarURL;
            }
        }

        private void LoadAgentSummaryMain() {
            //Load Agent Identity
            AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;

            ReloadAgentSummaryHtml();
            IsLoadedCRM = false;
            IsLoadedSummary = false;
            if (!LoginInfo.wIsDICJ) {
                VisSwitchPageBtn = true;
            }

            if (ShowAgentSummary) { LoadAgentSummary(); } else { LoadCRMDashboard(); }

            if (!DefaultExpandCRMBar) {
                __loadCRMAfterExpandRightBar = true;
                __loadCRMAfterExpandTopBar = true;
            }

            //Load Bar
            if (__crmBarV2_OnOff && DefaultExpandCRMBar) {
                UcCRMRightBarVM.UpdatePageAgentCodeIn(__PageAgentCodeIn);
                UpdateCRMBarAuthorized();
                new Task(() => { UcCRMTopBarVM.LoadAgentCRMBar(GetAgentSummaryRt.pAgentCodeIn); }).Start();
                new Task(() => { UcCRMRightBarVM.LoadAgentCRMBar(GetAgentSummaryRt.pAgentCodeIn); }).Start();

            }


        }

        private void LoadAgentSummary() {
            if (LoginInfo.wIsDICJ) {
                CurrentView = AgentSummary_DICJView;
            } else {
                CurrentView = AgentSummaryView;
            }

            ShowCRMDashboard = false;
            ShowAgentSummary = true;
            txtSwitchPageBtn = Lang.global_txtAgentCRMDashboard;
            Set_CommandEnable(CommandLst.SaveCommand, true);
            if (base.IsPopup && LoginInfo.wIsDICJ) {
                this.AgentSummary_DICJViewModel.IsDashboardPopUp = true;
            } else if (base.IsPopup) {
                this.AgentSummaryViewModel.IsDashboardPopUp = true;
            }
            if (!IsLoadedSummary) {
                if (LoginInfo.wIsDICJ) {
                    this.AgentSummary_DICJViewModel.GetAgentSummaryRt = this.GetAgentSummaryRt;
                    this.AgentSummary_DICJViewModel.Load_AgentSummary(base.UpdateUserRid);
                } else {
                    this.AgentSummaryViewModel.GetAgentSummaryRt = this.GetAgentSummaryRt;
                    this.AgentSummaryViewModel.Load_AgentSummary(base.UpdateUserRid);
                }
                __PageAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn;
                IsLoadedSummary = true;
            }


        }
        private void LoadCRMDashboard() {
            CurrentView = CRMDashboardView;
            ShowCRMDashboard = true;
            ShowAgentSummary = false;
            txtSwitchPageBtn = Lang.txtAgentSummaryView;
            Set_CommandEnable(CommandLst.SaveCommand, false);
            if (base.IsPopup) {
                this.CRMDashboardViewModel.IsDashboardPopUp = true;
            }
            if (!IsLoadedCRM) {
                this.CRMDashboardViewModel.GetAgentSummaryRt = this.GetAgentSummaryRt;
                this.CRMDashboardViewModel.LoadCRMashboard();
                __PageAgentCodeIn = this.GetAgentSummaryRt.pAgentCodeIn;
                IsLoadedCRM = true;
            }
        }

        private void OnSwitchPageCommand() {


            if (!ShowCRMDashboard) {
                LoadCRMDashboard();
            } else {
                LoadAgentSummary();
            }

        }

        private void UpdateCRMBarAuthorized() {
            if (Authorized == null) {
                return;
            }

            UcCRMRightBarVM.UpdateAuthorized(Authorized);

        }

        private void CheckAgentIsCreateQualified() {
            //2018-09-04 OP#20576,會計開戶條件，每次入查数易都需要check
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                try {
                    SetBaseRp _rp = __repository.CheckAgentIsCreateQualified(new CheckAgentIsCreateQualifiedRt {
                        pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn
                    });

                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, _rp.msg);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                    throw ex;
                }
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pFunctionCd == "CRMBAR_SPECIAL_RIGHT") {

                if (pParam.bPageActionType.ToString() == "SHOWCRMRIGHTBAR") {
                    ShowCRMRightBar = true;
                } else if (pParam.bPageActionType.ToString() == "SHOWCRMTOPBAR") {
                    ShowCRMTopBar = true;
                }

            }

            if (pFunctionCd == "CRMBAR_SCHEDULE") {
                if (pParam.bPageActionType.ToString() == "SHOWCRMRIGHTBAR") {
                    ShowCRMRightBar = true;
                } else if (pParam.bPageActionType.ToString() == "SHOWCRMTOPBAR") {
                    ShowCRMTopBar = true;
                }
            }


            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        #endregion
    }


}
