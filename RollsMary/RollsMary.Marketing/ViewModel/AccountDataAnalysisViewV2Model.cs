using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.CRMDashboard;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Base.ViewModel.UserControls.CRMDashboard;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.UserControls.ViewModel;
using RollsMary.Marketing.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class AccountDataAnalysisV2ViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcMDChartTopInfoVM != null) {
                _UcMDChartTopInfoVM.Cleanup();
            }

            CleanupChart();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AccountDataAnalysisV2ViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnFilterAgentListFromChart);

            base.Cleanup();
        }

        #region "private properties"
        private IMarketingRepository __repository;
        public RelayCommand RightBarClickCommand { get; private set; }
        public RelayCommand ShowBarChartCommand { get; private set; }
        public RelayCommand VisTripFilterCommand { get; private set; }

        private string __selectedAgentCodeIn = "";
        #endregion "private properties"

        #region "constructor"
        public AccountDataAnalysisV2ViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
            ShowBarChartCommand = new RelayCommand(OnShowBarChartCommand);
            VisTripFilterCommand = new RelayCommand(OnVisTripFilterCommand);
        }
        #endregion

        #region "getter and setter"
        private bool __crmBarV2_OnOff = true;
        private bool __IsLeader = false;

        private MDChartGroupType __firstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
        public MDChartGroupType FirstPageLocation {
            get { return __firstPageLocation; }
            set { Set(() => FirstPageLocation, ref __firstPageLocation, value); }
        }

        private MDChartGroupType __secondPageLocation = MDChartGroupType.AccountMainStructureV2_Active;
        public MDChartGroupType SecondPageLocation {
            get { return __secondPageLocation; }
            set { Set(() => SecondPageLocation, ref __secondPageLocation, value); }
        }

        public bool IsLeader {
            get { return __IsLeader; }
            set { Set(() => IsLeader, ref __IsLeader, value); }
        }

        private bool _IsMember = true;
        public bool IsMember {
            get { return _IsMember; }
            set {
                Set(() => IsMember, ref _IsMember, value);
            }
        }

        private bool _IsMeetingOrDinner = true;
        public bool IsMeetingOrDinner {
            get { return _IsMeetingOrDinner; }
            set {
                Set(() => IsMeetingOrDinner, ref _IsMeetingOrDinner, value);
            }
        }

        private bool _IsShowMemberDtl = false;
        public bool IsShowMemberDtl {
            get { return _IsShowMemberDtl; }
            set {
                Set(() => IsShowMemberDtl, ref _IsShowMemberDtl, value);
            }
        }

        private bool __VisTeamStructure = false;
        public bool VisTeamStructure {
            get { return __VisTeamStructure; }
            set { Set(() => VisTeamStructure, ref __VisTeamStructure, value); }
        }
        private bool __VisMemberSpread = false;
        public bool VisMemberSpread {
            get { return __VisMemberSpread; }
            set { Set(() => VisMemberSpread, ref __VisMemberSpread, value); }
        }

        private string __firstPageName;
        public string FirstPageName {
            get { return __firstPageName; }
            set { Set(() => FirstPageName, ref __firstPageName, value); }
        }

        private string __secondPageName;
        public string SecondPageName {
            get { return __secondPageName; }
            set { Set(() => SecondPageName, ref __secondPageName, value); }
        }

        private bool __visFirstPage = false;
        public bool VisFirstPage {
            get { return __visFirstPage; }
            set { Set(() => VisFirstPage, ref __visFirstPage, value); }
        }

        private bool __visSecondPage = false;
        public bool VisSecondPage {
            get { return __visSecondPage; }
            set { Set(() => VisSecondPage, ref __visSecondPage, value); }
        }

        private bool __visAccountStructure = false;
        public bool VisAccountStructure {
            get { return __visAccountStructure; }
            set { Set(() => VisAccountStructure, ref __visAccountStructure, value); }
        }

        private bool __visAgent = false;
        public bool VisAgent {
            get { return __visAgent; }
            set { Set(() => VisAgent, ref __visAgent, value); }
        }

        private bool __visLocation = false;
        public bool VisLocation {
            get { return __visLocation; }
            set { Set(() => VisLocation, ref __visLocation, value); }
        }

        private bool __visPlaceIn = false;
        public bool VisPlaceIn {
            get { return __visPlaceIn; }
            set { Set(() => VisPlaceIn, ref __visPlaceIn, value); }
        }

        private bool __visNoOfDays = false;
        public bool VisNoOfDays {
            get { return __visNoOfDays; }
            set { Set(() => VisNoOfDays, ref __visNoOfDays, value); }
        }

        private Visibility __visAchieve = Visibility.Collapsed;
        public Visibility VisAchieve {
            get { return __visAchieve; }
            set { Set(() => VisAchieve, ref __visAchieve, value); }
        }

        private Visibility __VisMarker = Visibility.Collapsed;
        public Visibility VisMarker {
            get { return __VisMarker; }
            set { Set(() => VisMarker, ref __VisMarker, value); }
        }

        private Visibility __VisContact = Visibility.Collapsed;
        public Visibility VisContact {
            get { return __VisContact; }
            set { Set(() => VisContact, ref __VisContact, value); }
        }

        private bool __visChart = true;
        public bool VisChart {
            get { return __visChart; }
            set {
                Set(() => VisChart, ref __visChart, value); IsShowChart = true;

                if (!VisChart) {
                    ShowCRMRightBar = false;
                    UcCRMRightBarVM = new UcCRMRightBarViewModel();


                }
            }
        }

        private bool __IsShowChart = true;
        public bool IsShowChart {
            get { return __IsShowChart; }
            set { Set(() => IsShowChart, ref __IsShowChart, value); }
        }

        private bool __VisTripFilterBtn = true;
        public bool VisTripFilterBtn {
            get { return __VisTripFilterBtn; }
            set { Set(() => VisTripFilterBtn, ref __VisTripFilterBtn, value); }
        }

        private bool __VisRatio = false;
        public bool VisRatio {
            get { return __VisRatio; }
            set { Set(() => VisRatio, ref __VisRatio, value); }
        }

        private bool __VisProduct = false;
        public bool VisProduct {
            get { return __VisProduct; }
            set { Set(() => VisProduct, ref __VisProduct, value); }
        }
        private bool __VisCredit = false;
        public bool VisCredit {
            get { return __VisCredit; }
            set { Set(() => VisCredit, ref __VisCredit, value); }
        }

        private bool __VisAppointment = false;
        public bool VisAppointment {
            get { return __VisAppointment; }
            set { Set(() => VisAppointment, ref __VisAppointment, value); }
        }

        private bool __VisIOURtnRatio = false;
        public bool VisIOURtnRatio {
            get { return __VisIOURtnRatio; }
            set { Set(() => VisIOURtnRatio, ref __VisIOURtnRatio, value); }
        }

        private bool __VisDating = false;
        public bool VisDating {
            get { return __VisDating; }
            set { Set(() => VisDating, ref __VisDating, value); }
        }

        private bool __VisTeamCompare = false;
        public bool VisTeamCompare {
            get { return __VisTeamCompare; }
            set { Set(() => VisTeamCompare, ref __VisTeamCompare, value); }
        }

        private bool __VisDining = false;
        public bool VisDining {
            get { return __VisDining; }
            set { Set(() => VisDining, ref __VisDining, value); }
        }

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    Task.Run(async () => { await GetTeamList(); }).Wait();
                    Task.Run(async () => { await LoadTeamMemberList(); }).Wait();

                    if (TeamList != null && TeamList.Count() > 0)
                        IsLeader = TeamList.Where(s => s.wYearMth == LoginInfo.wYearMth).Select(s => s.wRole).FirstOrDefault() != "MEMBER";

                    //UserId(臨時僅用于特別用戶Demo)
                    if (LoginInfo.wUserRid == 1000001124 || LoginInfo.wUserRid == 10000000019732) {
                        _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                            pControl = SearchControl.Text1,
                            pVisibility = false,
                            pSeq = 1,
                            pText_Text = Lang.global_txtUserID + "(臨時，僅用于Demo)",
                            pParentPanel = ParentPanel.NormalPanel,
                        });
                    }

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pVisibility = true,
                        pSeq = 2,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wVouYearMth,
                        pParentPanel = ParentPanel.NormalPanel,

                    });

                    _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.CheckBox1,
                        pVisibility = false,
                        pSeq = 3,
                        pCheckBox_Text = "用Demo數據(臨時，僅用于Demo)",
                        pParentPanel = ParentPanel.NormalPanel,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pSeq = 4,
                        pVisibility = false,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = new List<Option>(),
                        pUcList_ItemListName = Lang.global_txtTeam,
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = false,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = MemberList,
                        pUcList_ItemListName = Lang.global_txtTeamMember,
                        pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    filterTeamListByYearMonth();

                    // _spvm.UcDateVM.wIsEnabled = false;
                    // InitControl();
                }
                return _spvm;
            }
        }

        private UcMDChartTopInfoV2ViewModel _UcMDChartTopInfoVM;
        public UcMDChartTopInfoV2ViewModel UcMDChartTopInfoVM {
            get {
                if (_UcMDChartTopInfoVM == null) {
                    _UcMDChartTopInfoVM = new UcMDChartTopInfoV2ViewModel() { };
                }
                return _UcMDChartTopInfoVM;
            }
        }

        private UcMDChartTeamGroupStructureViewModel _UcMDChartTeamGroupStructureVM;
        public UcMDChartTeamGroupStructureViewModel UcMDChartTeamGroupStructureVM {
            get {
                if (_UcMDChartTeamGroupStructureVM == null) {
                    _UcMDChartTeamGroupStructureVM = new UcMDChartTeamGroupStructureViewModel() { };
                    _UcMDChartTeamGroupStructureVM.PropertyChanged += _UcMDChartTeamGroupStructureVM_PropertyChanged;
                }
                return _UcMDChartTeamGroupStructureVM;
            }
        }

        private void _UcMDChartTeamGroupStructureVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedTeamID" && (VisTeamStructure || VisMemberSpread))
                OnShowPageCommand("MemeberSpread", e);
        }



        private UcMDTeamListViewModel _UcMDTeamListVM;
        public UcMDTeamListViewModel UcMDTeamListVM {
            get {
                if (_UcMDTeamListVM == null) {
                    _UcMDTeamListVM = new UcMDTeamListViewModel() { };
                }
                return _UcMDTeamListVM;
            }
        }

        private UcMDTeamMemberListViewModel _UcMDTeamMemberListVM;
        public UcMDTeamMemberListViewModel UcMDTeamMemberListVM {
            get {
                if (_UcMDTeamMemberListVM == null) {
                    _UcMDTeamMemberListVM = new UcMDTeamMemberListViewModel() { };
                }
                return _UcMDTeamMemberListVM;
            }
        }

        private UcMDChartAccountStructureViewModel _UcMDChartAccountStructureVM;
        public UcMDChartAccountStructureViewModel UcMDChartAccountStructureVM {
            get {
                if (_UcMDChartAccountStructureVM == null) {
                    _UcMDChartAccountStructureVM = new UcMDChartAccountStructureViewModel();
                }
                return _UcMDChartAccountStructureVM;
            }
            set { Set(() => UcMDChartAccountStructureVM, ref _UcMDChartAccountStructureVM, value); }
        }

        private UcMDChartAgentChangeViewModel _UcMDChartAgentChangeVM;
        public UcMDChartAgentChangeViewModel UcMDChartAgentChangeVM {
            get {
                if (_UcMDChartAgentChangeVM == null) {
                    _UcMDChartAgentChangeVM = new UcMDChartAgentChangeViewModel();
                }
                return _UcMDChartAgentChangeVM;
            }
            set { Set(() => UcMDChartAgentChangeVM, ref _UcMDChartAgentChangeVM, value); }
        }

        private UcMDChartAchieveViewModel _UcMDChartAchieveVM;
        public UcMDChartAchieveViewModel UcMDChartAchieveVM {
            get {
                if (_UcMDChartAchieveVM == null) {
                    _UcMDChartAchieveVM = new UcMDChartAchieveViewModel();
                }
                return _UcMDChartAchieveVM;
            }
            set { Set(() => UcMDChartAchieveVM, ref _UcMDChartAchieveVM, value); }
        }

        private UcMDChartMarkerViewModel _UcMDChartMarkerVM;
        public UcMDChartMarkerViewModel UcMDChartMarkerVM {
            get {
                if (_UcMDChartMarkerVM == null) {
                    _UcMDChartMarkerVM = new UcMDChartMarkerViewModel();
                }
                return _UcMDChartMarkerVM;
            }
            set { Set(() => UcMDChartMarkerVM, ref _UcMDChartMarkerVM, value); }
        }

        private UcMDChartContactViewModel _UcMDChartContactVM;
        public UcMDChartContactViewModel UcMDChartContactVM {
            get {
                if (_UcMDChartContactVM == null) {
                    _UcMDChartContactVM = new UcMDChartContactViewModel();
                }
                return _UcMDChartContactVM;
            }
            set { Set(() => UcMDChartContactVM, ref _UcMDChartContactVM, value); }
        }


        private UCMDAgentListV2ViewModel _UCMDAgentListVM;
        public UCMDAgentListV2ViewModel UCMDAgentListVM {
            get {
                if (_UCMDAgentListVM == null) {
                    _UCMDAgentListVM = new UCMDAgentListV2ViewModel() {
                        VisSearchPanel = System.Windows.Visibility.Collapsed
                    };
                    _UCMDAgentListVM.PropertyChanged += UCMDAgentListVM_PropertyChanged;
                }
                return _UCMDAgentListVM;
            }
        }

        private UcMDChartLocationViewModel _UcMDChartLocationVM;
        public UcMDChartLocationViewModel UcMDChartLocationVM {
            get {
                if (_UcMDChartLocationVM == null) {
                    _UcMDChartLocationVM = new UcMDChartLocationViewModel();
                }
                return _UcMDChartLocationVM;
            }
            set { Set(() => UcMDChartLocationVM, ref _UcMDChartLocationVM, value); }
        }

        private UcMDChartRatioViewModel _UcMDChartRatioVM;
        public UcMDChartRatioViewModel UcMDChartRatioVM {
            get {
                if (_UcMDChartRatioVM == null) {
                    _UcMDChartRatioVM = new UcMDChartRatioViewModel();
                }
                return _UcMDChartRatioVM;
            }
            set { Set(() => UcMDChartRatioVM, ref _UcMDChartRatioVM, value); }

        }

        private UcMDChartProductViewModel _UcMDChartProductVM;
        public UcMDChartProductViewModel UcMDChartProductVM {
            get {
                if (_UcMDChartProductVM == null) {
                    _UcMDChartProductVM = new UcMDChartProductViewModel();
                }
                return _UcMDChartProductVM;
            }
            set { Set(() => UcMDChartProductVM, ref _UcMDChartProductVM, value); }

        }

        private UcMDChartCreditViewModel _UcMDChartCreditVM;
        public UcMDChartCreditViewModel UcMDChartCreditVM {
            get {
                if (_UcMDChartCreditVM == null) {
                    _UcMDChartCreditVM = new UcMDChartCreditViewModel();
                }
                return _UcMDChartCreditVM;
            }
            set { Set(() => UcMDChartCreditVM, ref _UcMDChartCreditVM, value); }

        }


        private UcMDChartPlaceInViewModel _UcMDChartPlaceInVM;
        public UcMDChartPlaceInViewModel UcMDChartPlaceInVM {
            get {
                if (_UcMDChartPlaceInVM == null) {
                    _UcMDChartPlaceInVM = new UcMDChartPlaceInViewModel();
                }
                return _UcMDChartPlaceInVM;
            }
            set { Set(() => UcMDChartPlaceInVM, ref _UcMDChartPlaceInVM, value); }
        }


        private UcMDChartDatingViewModel _UcMDChartDatingVM;
        public UcMDChartDatingViewModel UcMDChartDatingVM {
            get {
                if (_UcMDChartDatingVM == null) {
                    _UcMDChartDatingVM = new UcMDChartDatingViewModel();
                }
                return _UcMDChartDatingVM;
            }
            set { Set(() => UcMDChartDatingVM, ref _UcMDChartDatingVM, value); }
        }

        private UcMDChartAppointmentViewModel _UcMDChartAppointmentVM;
        public UcMDChartAppointmentViewModel UcMDChartAppointmentVM {
            get {
                if (_UcMDChartAppointmentVM == null) {
                    _UcMDChartAppointmentVM = new UcMDChartAppointmentViewModel();
                }
                return _UcMDChartAppointmentVM;
            }
            set { Set(() => UcMDChartAppointmentVM, ref _UcMDChartAppointmentVM, value); }

        }

        private UCMDAgentTripListViewModel _UCMDAgentTripListVM;
        public UCMDAgentTripListViewModel UCMDAgentTripListVM {
            get {
                if (_UCMDAgentTripListVM == null) {
                    _UCMDAgentTripListVM = new UCMDAgentTripListViewModel() {
                        BaseParentTypeKey = this.TypeKey
                    };
                }
                return _UCMDAgentTripListVM;
            }
        }

        private UcMDChartMemberSpreadViewModel _UcMDChartMemberSpreadVM;
        public UcMDChartMemberSpreadViewModel UcMDChartMemberSpreadVM {
            get {
                if (_UcMDChartMemberSpreadVM == null) {
                    _UcMDChartMemberSpreadVM = new UcMDChartMemberSpreadViewModel();
                }
                return _UcMDChartMemberSpreadVM;
            }
            set { Set(() => UcMDChartMemberSpreadVM, ref _UcMDChartMemberSpreadVM, value); }

        }

        private UcMDChartNoOfDaysViewModel _UcMDChartNoOfDaysVM;
        public UcMDChartNoOfDaysViewModel UcMDChartNoOfDaysVM {
            get {
                if (_UcMDChartNoOfDaysVM == null) {
                    _UcMDChartNoOfDaysVM = new UcMDChartNoOfDaysViewModel();
                }
                return _UcMDChartNoOfDaysVM;
            }
            set { Set(() => UcMDChartNoOfDaysVM, ref _UcMDChartNoOfDaysVM, value); }
        }

        private UcMDChartIOURtnRatioViewModel _UcMDChartIOURtnRatioVM;
        public UcMDChartIOURtnRatioViewModel UcMDChartIOURtnRatioVM {
            get {
                if (_UcMDChartIOURtnRatioVM == null) {
                    _UcMDChartIOURtnRatioVM = new UcMDChartIOURtnRatioViewModel();
                }
                return _UcMDChartIOURtnRatioVM;
            }
            set { Set(() => UcMDChartIOURtnRatioVM, ref _UcMDChartIOURtnRatioVM, value); }

        }

        private UcMDChartTeamCompareViewModel _UcMDChartTeamCompareVM;
        public UcMDChartTeamCompareViewModel UcMDChartTeamCompareVM {
            get {
                if (_UcMDChartTeamCompareVM == null) {
                    _UcMDChartTeamCompareVM = new UcMDChartTeamCompareViewModel();
                }
                return _UcMDChartTeamCompareVM;
            }
            set { Set(() => UcMDChartTeamCompareVM, ref _UcMDChartTeamCompareVM, value); }

        }

        private UcMDChartDiningViewModel _UcMDChartDiningVM;
        public UcMDChartDiningViewModel UcMDChartDiningVM {
            get {
                if (_UcMDChartDiningVM == null) {
                    _UcMDChartDiningVM = new UcMDChartDiningViewModel();
                }
                return _UcMDChartDiningVM;
            }
            set { Set(() => UcMDChartDiningVM, ref _UcMDChartDiningVM, value); }
        }


        private UcCRMRightBarViewModel _UcCRMRightBarVM;
        public UcCRMRightBarViewModel UcCRMRightBarVM {
            get {
                if (_UcCRMRightBarVM == null && __crmBarV2_OnOff) {
                    _UcCRMRightBarVM = new UcCRMRightBarViewModel();
                }
                return _UcCRMRightBarVM;
            }
            set { Set(() => UcCRMRightBarVM, ref _UcCRMRightBarVM, value); }
        }

        private List<GetTeamListByUsrIdResult> __teamListByUsrIdResultList;
        public List<GetTeamListByUsrIdResult> TeamList {
            get { return __teamListByUsrIdResultList; }
            set { Set(() => TeamList, ref __teamListByUsrIdResultList, value); }
        }

        private List<GetMDTeamList_MDD_V2Result> __SelectedTeamList;
        public List<GetMDTeamList_MDD_V2Result> SelectedTeamList {
            get { return __SelectedTeamList; }
            set { Set(() => SelectedTeamList, ref __SelectedTeamList, value); }
        }


        private List<Option> _MemberList;
        public List<Option> MemberList {
            get { return _MemberList; }
            set { Set(() => MemberList, ref _MemberList, value); }
        }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMBar == true; } }

        private bool __showCRMRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); } }

        #endregion "getter and setter"

        #region Commands
        private ICommand _ShowPage_Command;
        public ICommand ShowPage_Command {
            get {
                if (_ShowPage_Command == null) {
                    _ShowPage_Command = new RelayCommand<object>((param) => OnShowPageCommand(param, null));
                }
                return _ShowPage_Command;
            }
        }

        #endregion

        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MD_ACCOUNTDATAANALYSISV2;
            ModuleTitle = Lang.typeMD_ACCOUNTDATAANALYSISV2_Core;
            TitleName = Lang.typeMD_ACCOUNTDATAANALYSISV2_Core;
            LoginInfo.wUserRid = 10000000010060;
            base.Set_ViewModel();
        }

        public override void Preload() {


            Run_Base_Command(CommandLst.SearchCommand);
            LoadRegisterData();
            ShowCRMRightBar = false;
            UcMDChartTopInfoVM.OnTopbarPartClicked += OnShowPageCommand;
            UcMDTeamListVM.OnRowSelecting += OnTeamListSelected;
            UcMDTeamListVM.OnCompareButtonClick += OnShowCompareCommand;

            UcMDChartTopInfoVM.IsMember = false;
            IsMember = false;
            IsMeetingOrDinner = false;

            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion "public function"

        #region "private function"
        private void LoadData() {

            if (_spvm != null) {
                _spvm.ShowShortSearchPanel();
            }

            ResetUI();
            LoadTopInfoData();
            LoadAgentList();
            LoadTeamList();
            LoadAccountStructure();
        }



        private void LoadTopInfoData() {
            long _usrID = 0;
            long.TryParse(_spvm.wText1, out _usrID);
            UcMDChartTopInfoVM.pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "";
            UcMDChartTopInfoVM.UsrID = _usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;
            UcMDChartTopInfoVM.Role = (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "";
            UcMDChartTopInfoVM.TeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
            UcMDChartTopInfoVM.IsMember = (UcMDChartTopInfoVM.Role == "MEMBER");
            //UcMDChartTopInfoVM.TeamGroupID = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.pYearMth && q.wTeamRID == UcMDChartTopInfoVM.TeamRID).Select(s => s.wGroupID).FirstOrDefault();
            UcMDChartTopInfoVM.PreLoad();
        }

        private void LoadAccountStructure() {
            long _usrID = 0;
            VisAccountStructure = true;
            VisFirstPage = true;
            VisSecondPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAccountStructure;
            SecondPageName = Lang.typeStatus_A;
            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
            SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Active;

            UcMDChartAccountStructureVM = new UcMDChartAccountStructureViewModel();
            UcMDChartAccountStructureVM.VisActive = true;
            UcMDChartAccountStructureVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartAccountStructureVM.LoadData();
        }

        private void LoadAgentChange() {
            long _usrID = 0;
            VisAgent = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAgentChange;
            FirstPageLocation = MDChartGroupType.AgentChange;

            UcMDChartAgentChangeVM = new UcMDChartAgentChangeViewModel();
            UcMDChartAgentChangeVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartAgentChangeVM.LoadData();
        }

        private void LoadAgentList() {
            long _usrID = 0;
            string _sort = "DEFAULT";

            long.TryParse(_spvm.wText1, out _usrID);
            _usrID = (_usrID == 0) ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;

            UCMDAgentListVM.SearchPanelVM.ClearControl();
            UCMDAgentListVM.UsrID = _usrID.ToString();
            UCMDAgentListVM.YearMth = _spvm.UcDateVM.wYearMth;
            UCMDAgentListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
            UCMDAgentListVM.TeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
            UCMDAgentListVM.Sort = _sort;

            UCMDAgentListVM.SearchLstCommand.Execute(null);
        }

        void LoadTeamList() {
            long _usrID = 0;
            string _sort = "DEFAULT";

            long.TryParse(_spvm.wText1, out _usrID);
            _usrID = (_usrID == 0) ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;

            UcMDTeamListVM.SearchPanelVM.ClearControl();
            UcMDTeamListVM.UsrID = _usrID.ToString();
            UcMDTeamListVM.YearMth = _spvm.UcDateVM.wYearMth;
            UcMDTeamListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
            UcMDTeamListVM.Sort = _sort;
            UcMDTeamListVM.SearchLstCommand.Execute(null);
        }

        void LoadTeamMemberListUC() {
            long _usrID = 0;
            string _sort = "DEFAULT";

            long.TryParse(_spvm.wText1, out _usrID);
            _usrID = (_usrID == 0) ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID;

            UcMDTeamMemberListVM.SearchPanelVM.ClearControl();
            UcMDTeamMemberListVM.UsrID = _usrID.ToString();
            UcMDTeamMemberListVM.YearMth = _spvm.UcDateVM.wYearMth;
            UcMDTeamMemberListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
            UcMDTeamMemberListVM.TeamId = 10000000010039;//(_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
            UcMDTeamMemberListVM.Sort = _sort;
            UcMDTeamMemberListVM.SearchLstCommand.Execute(null);
        }

        private void LoadLocation(string pGroupType) {
            long _usrID = 0;
            VisLocation = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtLocation;
            FirstPageLocation = MDChartGroupType.LocationSummary;

            UcMDChartLocationVM = new UcMDChartLocationViewModel();
            UcMDChartLocationVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartLocationVM.LoadData(pGroupType);
        }
        private void LoadRatio() {
            long _usrID = 0;
            VisRatio = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.wShareRate;
            FirstPageLocation = MDChartGroupType.WorkingStatus;

            UcMDChartRatioVM = new UcMDChartRatioViewModel();
            UcMDChartRatioVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartRatioVM.LoadData();
        }

        private void LoadProduct(string pGroupType) {
            long _usrID = 0;
            VisProduct = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtMDChartGroupType_Product;
            FirstPageLocation = MDChartGroupType.Product;

            UcMDChartProductVM = new UcMDChartProductViewModel();
            UcMDChartProductVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartProductVM.LoadData(pGroupType);
        }

        private void LoadCredit() {
            long _usrID = 0;
            VisCredit = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtNewCredit;
            FirstPageLocation = MDChartGroupType.New_Credit;

            UcMDChartCreditVM = new UcMDChartCreditViewModel();
            UcMDChartCreditVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartCreditVM.LoadData();
        }

        private void LoadAppointment() {
            long _usrID = 0;
            VisAppointment = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAppointmentStatus;
            FirstPageLocation = MDChartGroupType.Appointment;

            UcMDChartAppointmentVM = new UcMDChartAppointmentViewModel();
            UcMDChartAppointmentVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartAppointmentVM.LoadData();
        }

        private void LoadIOURtnRatio(long teamId) {
            long _usrID = 0;
            long _TeamId = teamId;
            VisIOURtnRatio = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtIOURtnRatio;
            FirstPageLocation = MDChartGroupType.IOURtnRatio;

            if (UcMDTeamListVM.SelectedDataSetTeam != null) _TeamId = UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0;

            UcMDChartIOURtnRatioVM = new UcMDChartIOURtnRatioViewModel();

            _usrID = 10000000010060;
            //_TeamId = 10000000010039;

            UcMDChartIOURtnRatioVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : ""
                                        , _TeamId);
            UcMDChartIOURtnRatioVM.LoadData();
        }

        private void LoadTeamGroupStructureChart(string pType) {
            long _usrID = 0;
            VisTeamStructure = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;



            UcMDChartTeamGroupStructureVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", pType);
            UcMDChartTeamGroupStructureVM.LoadData();


        }

        private void LoadMemeberSpread() {
            long _usrID = 0;

            VisMemberSpread = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;
            VisSecondPage = true;
            SecondPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtMemberSpread;
            SecondPageLocation = MDChartGroupType.MemberSpread;
            VisSecondPage = true;

            UcMDChartMemberSpreadVM = new UcMDChartMemberSpreadViewModel();

            //_usrID = 10000000010060;
            //_TeamId = 10000000010039;

            UcMDChartMemberSpreadVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", UcMDChartTeamGroupStructureVM.SelectedTeamID
                                        );

            UcMDChartMemberSpreadVM.LoadData();

        }


        private void LoadTeamCompare(List<GetMDTeamList_MDD_V2Result> pList) {
            long _usrID = 0;
            long _TeamId = 0;
            VisTeamCompare = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;
            VisSecondPage = true;
            SecondPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtTeamStructure;
            SecondPageLocation = MDChartGroupType.TeamCompare;
            VisSecondPage = true;

            UcMDChartTeamCompareVM = new UcMDChartTeamCompareViewModel();

            //_usrID = 10000000010060;
            //_TeamId = 10000000010039;

            UcMDChartTeamCompareVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : ""
                                        , _TeamId, pList);

            UcMDChartTeamCompareVM.LoadData();

        }

        private void LoadPlaceIn() {
            long _usrID = 0;
            VisPlaceIn = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtPlaceIn;
            FirstPageLocation = MDChartGroupType.CurYearMthPlaceIn;

            UcMDChartPlaceInVM = new UcMDChartPlaceInViewModel();
            UcMDChartPlaceInVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartPlaceInVM.LoadData();
        }

        private void LoadNoOfDays() {
            long _usrID = 0;
            VisNoOfDays = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtNumOfDay;
            FirstPageLocation = MDChartGroupType.NoOfDays;

            UcMDChartNoOfDaysVM = new UcMDChartNoOfDaysViewModel();
            UcMDChartNoOfDaysVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartNoOfDaysVM.LoadData();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pFunctionCd == "CRMBAR_SCHEDULE" && pActionType == "VIEW") {
                UpdateCRMBarAuthorized();

                new Task(() => { UcCRMRightBarVM.LoadAgentCRMBar(pParam.bAgentCodeIn); }).Start();
            }
        }

        private void UpdateCRMBarAuthorized() {
            if (Authorized == null) {
                return;
            }
            UcCRMRightBarVM.UpdateAuthorized(Authorized);
        }

        private void LoadCRMBAR(string pAgentCodeIn) {
            if (__crmBarV2_OnOff) {
                __PageAgentCodeIn = __selectedAgentCodeIn;
                string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                Check_ActionCodeProcess("VIEW", new ModelBase() { bAgentCodeIn = pAgentCodeIn }, _crmBarFunctionCd, null);

            }
        }

        private void OnLoadCRMBar() {

            //foreach (var item in CustomerLst) {
            //    (from p in item.PlaceCustomerDataLst select p).ToList().ForEach(x => x.GetRollTranInForPlaceByCageV2Data.wIsSelected = false);
            //}

            //((CustomerDataItem)pData).GetRollTranInForPlaceByCageV2Data.wIsSelected = true;

            // __selectedAgentCodeIn = ((CustomerDataItem)pData).GetRollTranInForPlaceByCageV2Data.wAgentCodeIn;

            if (UCMDAgentListVM != null && __selectedAgentCodeIn != UCMDAgentListVM.SelectedDataSetAgent.wAgentCodeIn) {
                __selectedAgentCodeIn = UCMDAgentListVM.SelectedDataSetAgent.wAgentCodeIn;

                if (ShowCRMRightBar == true) {
                    UcCRMRightBarVM.UpdateAuthorized(null);
                    UcCRMRightBarVM.UpdatePageAgentCodeIn(__selectedAgentCodeIn);
                    LoadCRMBAR(__selectedAgentCodeIn);
                }
            } else {
                __selectedAgentCodeIn = "";
            }
        }

        private void OnRightBarClickCommand() {

            if ((!VisChart && string.IsNullOrEmpty(UCMDAgentTripListVM.AgentCodeIn)) || (VisChart && UCMDAgentListVM.SelectedDataSetAgent == null)) {
                ShowCRMRightBar = false;
                ShowMessage(DialogType.Caution, Lang.txtMsgChooseAgentOnList);
            } else
                ShowCRMRightBar = !ShowCRMRightBar;

            if (ShowCRMRightBar == true) {
                UcCRMRightBarVM.UpdateAuthorized(null);
                UcCRMRightBarVM.UpdatePageAgentCodeIn(__selectedAgentCodeIn);
                LoadCRMBAR(__selectedAgentCodeIn);
            }
        }
        private void OnShowBarChartCommand() {
            IsShowChart = !IsShowChart;
        }
        private void OnVisTripFilterCommand() {
            if (UCMDAgentTripListVM.VisSearchPanel == Visibility.Visible) UCMDAgentTripListVM.VisSearchPanel = Visibility.Collapsed; else UCMDAgentTripListVM.VisSearchPanel = Visibility.Visible;
        }


        private async Task GetTeamList() {
            try {
                GetTeamListByUsrIdRt _rt = new GetTeamListByUsrIdRt() {
                    pUsrId = LoginInfo.wUserRid.ToString()
                };

                GetTeamListByUsrIdRp _rp = await __repository.GetTeamListByUsrId(_rt);

                //_lst.Add(new Option() { Title = Lang.btnSelAll, Key = "0", wDescr = "" });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamList = _rp.wLst.ToList<GetTeamListByUsrIdResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                filterTeamListByYearMonth();
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private async Task LoadTeamMemberList(long pTeamRid = 0) {
            List<Option> _mbrList = new List<Option>();

            try {
                if (pTeamRid > 0) {
                    GetTeamMemberList_MarketingRp _u = await __repository.GetTeamMemberList_MarketingAsync(new GetTeamMemberList_MarketingRt() { pTeamRid = pTeamRid, pYearMth = (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "" });

                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        foreach (GetTeamMemberList_MarketingResult _item in _u.wLst.Where(s => s.wRole == "MEMBER" || s.wUsrRID == (LoginInfo.wUserRid ?? 0))) {
                            _mbrList.Add(new Option { Title = _item.wCName, Key = _item.wUsrRID.ToString(), wDescr = _item.wRole });
                        }
                    }
                } else {
                    _mbrList.Add(new Option { Title = string.Empty, Key = (LoginInfo.wUserRid ?? 0).ToString(), wDescr = string.Empty });
                }

                MemberList = _mbrList;
            } catch (Exception _ex) {
            }
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem" && _spvm.UcList1VM.SelectedValue == "") {
                _spvm.UcList1VM.SelectedValue = "0";
            }

            if (e.PropertyName == "SelectedItem") {
                long _teamRid = 0;
                if (_spvm.UcList1VM != null && _spvm.UcList1VM.ItemList.Count() > 0 && !string.IsNullOrEmpty(_spvm.UcList1VM.Key))
                    _teamRid = long.Parse(_spvm.UcList1VM.Key ?? "0");
                Task.Run(async () => { await LoadTeamMemberList(_teamRid); }).Wait();
                _spvm.UcList2VM.ItemList = MemberList;
                _spvm.UcList2VM.SelectedValue = (LoginInfo.wUserRid ?? 0).ToString();
            }
        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wYear" || e.PropertyName == "wMonth") {
                filterTeamListByYearMonth();
            }
        }

        private void UCMDAgentListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (UCMDAgentListVM.SelectedDataSetAgent != null) {
                if (e.PropertyName == "SelectedDataSetAgent" && __selectedAgentCodeIn != UCMDAgentListVM.SelectedDataSetAgent.wAgentCodeIn) {
                    OnLoadCRMBar();
                } else if (UCMDAgentListVM.SelectedDataSetAgent == null) {
                    ShowCRMRightBar = false;

                }
            }
        }

        private void filterTeamListByYearMonth() {
            if (_spvm.UcList1VM != null && TeamList != null) {
                List<Option> _lst = new List<Option>();

                foreach (GetTeamListByUsrIdResult _result in TeamList) {

                    if (
                            (_spvm.UcDateVM.wYearMth == LoginInfo.wYearMth && _result.wYearMth == "")
                            ||
                            _spvm.UcDateVM.wYearMth == _result.wYearMth
                        ) {
                        _lst.Add(new Option() { Title = _result.wName, Key = _result.wTeamRID.ToString(), wDescr = _result.wRole });
                    }
                }

                if (_lst.Count() <= 0)
                    _lst.Add(new Option { Title = string.Empty, Key = "0", wDescr = string.Empty });

                _spvm.UcList1VM.ItemList = _lst;
            }
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnFilterAgentListFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnFilterAgentListFromChart);
        }

        private void OnFilterAgentListFromChart(ChartDisplayModelMessage _message) {
            UCMDAgentListVM.AgentListStr = _message.wGroupAgentList;
            UCMDAgentListVM.Title = GetAgentListTitle(_message.wGroupTypeCode);
        }

        private string GetAgentListTitle(string wGroupTypeCode) {
            string _rtn = Lang.txtMDAgentList;

            switch (wGroupTypeCode) {
                case "Account_Main_Structure_SummaryV2_Active":
                    _rtn = Lang.txtAgentList_Active;
                    break;
                case "Account_Main_Structure_SummaryV2_Inactive":
                    _rtn = Lang.txtAgentList_Inactive;
                    break;
                case "Account_Main_Structure_SummaryV2_BlackList":
                    _rtn = Lang.txtAgentList_BlackList;
                    break;
                case "AccountMainStructureV2_Active_ACTIVE_NOCREDIT":
                    _rtn = Lang.txtAgentList_Active_NoCredit;
                    break;
                case "AccountMainStructureV2_Active_CREDIT_ACTIVE":
                    _rtn = Lang.txtAgentList_Credit_Active;
                    break;
                case "AccountMainStructureV2_Active_CREDIT_INACTIVE":
                    _rtn = Lang.txtAgentList_Credit_InActive;
                    break;
                case "AccountMainStructureV2_Active_CREDIT_BOSS_SPECIAL_CREDIT_ACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_Credit_Active;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIALCREDIT_INACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_Credit_InActive;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_NOCREDIT_ACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_NoCredit_Active;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_NOCREDIT_INVACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_NoCredit_InActive;
                    break;
                case "AccountMainStructureV2_Active_BLACKLIST":
                    _rtn = Lang.txtAgentList_BlackList;
                    break;
                case "AccountMainStructureV2_Active_INACTIVE":
                    _rtn = Lang.txtAgentList_Inactive;
                    break;
                case "AccountMainStructureV2_Active_INACTIVE_NORETURN":
                    _rtn = Lang.txtAgentList_Inactive_NoReturn;
                    break;
                case "AgentChange_NEWAGENT":
                    _rtn = Lang.txtAgentList_NEWAGENT;
                    break;
                case "AgentChange_CURRENTAGENT":
                    _rtn = Lang.txtAgentList_CurrentAgent;
                    break;
                case "AgentChange_FLOWAGENT":
                    _rtn = Lang.txtAgentList_FlowAgent;
                    break;
                case "WorkingStatusActive":
                    _rtn = Lang.txtAgentList_WorkingStatusActive;
                    break;
                case "WorkingStatusInactive":
                    _rtn = Lang.txtAgentList_WorkingStatusInactive;
                    break;
                case "LOCATION_MACAU_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_MACAU_ACTIVE;
                    break;
                case "LOCATION_AUSTRALIA_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_AUSTRALIA_ACTIVE;
                    break;
                case "LOCATION_KOREA_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_KOREA_ACTIVE;
                    break;
                case "LOCATION_PHILIPPINES_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_PHILIPPINES_ACTIVE;
                    break;
                case "LOCATION_VIETNAM_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_VIETNAM_ACTIVE;
                    break;
                case "NOGROUP_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_NOGROUP_ACTIVE;
                    break;
                case "LOCATION_FOREIGN_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_FOREGIN_ACTIVE;
                    break;
                case "LOCATION_MACAU_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_MACAU_INACTIVE;
                    break;
                case "LOCATION_AUSTRALIA_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_AUSTRALIA_INACTIVE;
                    break;
                case "LOCATION_KOREA_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_KOREA_INACTIVE;
                    break;
                case "LOCATION_PHILIPPINES_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_PHILIPPINES_INACTIVE;
                    break;
                case "LOCATION_VIETNAM_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_VIETNAM_INACTIVE;
                    break;
                case "NOGROUP_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_NOGROUP_INACTIVE;
                    break;
                case "LOCATION_FOREIGN_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_FOREGIN_INACTIVE;
                    break;
                case "LocationMacau":
                    _rtn = Lang.txtAgentList_LOCATION_MACAU;
                    break;
                case "LocationPhilippines":
                    _rtn = Lang.txtAgentList_LOCATION_PHILIPPINES;
                    break;
                case "LocationKorea":
                    _rtn = Lang.txtAgentList_LOCATION_KOREA;
                    break;
                case "LocationAustralia":
                    _rtn = Lang.txtAgentList_LOCATION_AUSTRALIA;
                    break;
                case "LocationVietnam":
                    _rtn = Lang.txtAgentList_LOCATION_VIETNAM;
                    break;
                case "LocationCambodia":
                    _rtn = Lang.txtAgentList_LOCATION_CAMBODIA;
                    break;
                case "LocationForeign":
                    _rtn = Lang.txtAgentList_LOCATION_FOREGIN;
                    break;
                case "LocationMacau_LOCATION_MACAU_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_MACAU + "-" + Lang.txtActive;
                    break;
                case "LocationPhilippines_LOCATION_PHILIPPINES_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_PHILIPPINES + "-" + Lang.txtActive; ;
                    break;
                case "LocationKorea_LOCATION_KOREA_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_KOREA + "-" + Lang.txtActive; ;
                    break;
                case "LocationAustralia_LOCATION_AUSTRALIA_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_AUSTRALIA + "-" + Lang.txtActive; ;
                    break;
                case "LocationVietnam_LOCATION_VIETNAM_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_VIETNAM + "-" + Lang.txtActive; ;
                    break;
                case "LocationCambodia_LOCATION_CAMBODIA_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_CAMBODIA + "-" + Lang.txtActive; ;
                    break;
                case "LocationForeign_LOCATION_FOREIGN_ACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_FOREGIN + "-" + Lang.txtActive; ;
                    break;
                case "LocationMacau_LOCATION_MACAU_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_MACAU + "-" + Lang.txtInactive;
                    break;
                case "LocationPhilippines_LOCATION_PHILIPPINES_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_PHILIPPINES + "-" + Lang.txtInactive; ;
                    break;
                case "LocationKorea_LOCATION_KOREA_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_KOREA + "-" + Lang.txtInactive; ;
                    break;
                case "LocationAustralia_LOCATION_AUSTRALIA_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_AUSTRALIA + "-" + Lang.txtInactive; ;
                    break;
                case "LocationVietnam_LOCATION_VIETNAM_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_VIETNAM + "-" + Lang.txtInactive; ;
                    break;
                case "LocationCambodia_LOCATION_CAMBODIA_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_CAMBODIA + "-" + Lang.txtInactive; ;
                    break;
                case "LocationForeign_LOCATION_FOREIGN_INACTIVE":
                    _rtn = Lang.txtAgentList_LOCATION_FOREGIN + "-" + Lang.txtInactive; ;
                    break;
                case "TotalRollingCNY":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtCNY;
                    break;
                case "TotalRollingOperate":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtOperate;
                    break;
                case "TotalRollingTelebet":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtTelebet;
                    break;
                case "TotalRollingCNY_USED":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtCNY + "-" + Lang.txtInUsed;
                    break;
                case "TotalRollingOperate_USED":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtOperate + "-" + Lang.txtInUsed;
                    break;
                case "TotalRollingTelebet_USED":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtTelebet + "-" + Lang.txtInUsed;
                    break;
                case "TotalRollingCNY_NOTUSE":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtCNY + "-" + Lang.txtNotUsed;
                    break;
                case "TotalRollingOperate_NOTUSE":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtOperate + "-" + Lang.txtNotUsed;
                    break;
                case "TotalRollingTelebet_NOTUSE":
                    _rtn = Lang.txtAgentList_Product + "-" + Lang.txtTelebet + "-" + Lang.txtNotUsed;
                    break;
                case "AppointmentValid":
                    _rtn = Lang.txtAgentLst_AppointmentValid;
                    break;
                case "AppointmentInValid":
                    _rtn = Lang.txtAgentLst_AppointmentInValid;
                    break;

                default:
                    _rtn = Lang.txtMDAgentList;
                    break;

            }

            return _rtn;
        }

        private void LoadAchieveChart() {
            VisFirstPage = true;
            VisAchieve = Visibility.Visible;

            long _usrID = 0;
            FirstPageName = "(" + (UcMDChartTopInfoVM.UserName ?? "") + ")" + Lang.txtAchievements;
            UcMDChartAchieveVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            //UcMDChartTeamGroupStructureVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "");
            UcMDChartAchieveVM.LoadData();
            //UcMDChartTeamGroupStructureVM.LoadData();
        }

        private void LoadMarkerChart() {
            VisFirstPage = true;
            VisMarker = Visibility.Visible;

            long _usrID = 0;
            FirstPageName = "(" + (UcMDChartTopInfoVM.UserName ?? "") + ")" + Lang.CashTypeIOU;
            UcMDChartMarkerVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartMarkerVM.LoadData();
        }

        void LoadDating() {
            long _usrID = 0;
            long _TeamId = 0;
            VisDating = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.typeTASK_MEETING_Core;
            FirstPageLocation = MDChartGroupType.Dating;

            if (UcMDTeamListVM.SelectedDataSetTeam != null) _TeamId = UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0;

            UcMDChartDatingVM = new UcMDChartDatingViewModel();

            _usrID = 10000000010060;
            _TeamId = 10000000010039;

            UcMDChartDatingVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "");
            UcMDChartDatingVM.LoadData();
        }

        void LoadContactChart() {

            VisFirstPage = true;
            VisContact = Visibility.Visible;

            long _usrID = 0;
            FirstPageName = "(" + (UcMDChartTopInfoVM.UserName ?? "") + ")" + Lang.txtContect;
            UcMDChartContactVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "", (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0);
            UcMDChartContactVM.LoadData();
        }

        void LoadTrip() {
            VisChart = false;
            VisFirstPage = true;

            FirstPageName = "(" + (UcMDChartTopInfoVM.UserName ?? "") + ")" + Lang.txtMDAgentTripList;
            UCMDAgentTripListVM.SearchPanelVM.ClearControl();
            UCMDAgentTripListVM.SearchPanelVM.AddControl("wGroupType", MDChartGroupType.TripType.ToString());
            UCMDAgentTripListVM.VisTitle = Visibility.Collapsed;
            UCMDAgentTripListVM.VisSearchPanel = Visibility.Visible;
            UCMDAgentTripListVM.YearMth = _spvm.UcDateVM.wYearMth;
            UCMDAgentTripListVM.Role = _spvm.UcList2VM.SelectedItem.wDescr ?? "";
            UCMDAgentTripListVM.TeamRID = (_spvm != null && _spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? long.Parse(_spvm.UcList1VM.SelectedItem.Key) : 0;
            UCMDAgentTripListVM.SearchLstCommand.Execute(null);
        }

        private void LoadDining() {
            long _usrID = 0;
            long _TeamId = 0;
            VisDining = true;
            VisFirstPage = true;
            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtDinner;
            FirstPageLocation = MDChartGroupType.Dinner;

            if (UcMDTeamListVM.SelectedDataSetTeam != null) _TeamId = UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0;

            UcMDChartDiningVM = new UcMDChartDiningViewModel();

            _usrID = 10000000010060;
            _TeamId = 10000000010039;

            UcMDChartDiningVM.SetRequest(_usrID == 0 ? long.Parse(_spvm.UcList2VM.Key ?? "0") : _usrID, (_spvm != null && _spvm.UcDateVM != null) ? _spvm.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, (_spvm != null && _spvm.UcList2VM != null && _spvm.UcList2VM.SelectedItem != null) ? _spvm.UcList2VM.SelectedItem.wDescr : "");
            UcMDChartDiningVM.LoadData();
        }

        void ResetUI() {
            //Visibility of chart beginning
            VisAchieve = Visibility.Collapsed;
            VisMarker = Visibility.Collapsed;
            VisContact = Visibility.Collapsed;
            VisAccountStructure = false;
            VisLocation = false;
            VisPlaceIn = false;
            VisNoOfDays = false;
            VisRatio = false;
            VisProduct = false;
            VisCredit = false;
            VisAppointment = false;
            VisIOURtnRatio = false;
            VisDating = false;
            VisDining = false;
            VisTeamCompare = false;
            VisTeamStructure = false;
            VisMemberSpread = false;
            //Visibility of chart ending

            //Visibility of chart/trip tracking beginning
            VisChart = true;

            //Visibility of chart/trip tracking ending

            //Visibility of others or other setting
            VisAgent = false;
            VisFirstPage = false;
            VisSecondPage = false;
            FirstPageName = string.Empty;
            SecondPageName = string.Empty;

            IsMeetingOrDinner = IsMember;
        }

        private void OnShowPageCommand(object pParam, EventArgs e) {
            ResetUI();
            if (pParam.ToString() != "MAINCHART" && pParam.ToString() != "FIRSTPAGE" && pParam.ToString() != "SECONDPAGE")
                CleanupChart();

            switch (pParam.ToString()) {
                case "ACCOUNTSTRUCTURE":
                case "MAINCHART":
                    if (UcMDChartAccountStructureVM == null)
                        LoadAccountStructure();
                    else {
                        VisAccountStructure = true;
                        VisFirstPage = true;
                        VisSecondPage = true;
                        FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAccountStructure;
                        SecondPageName = Lang.typeStatus_A;
                        FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                        SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Active;
                        UcMDChartAccountStructureVM.VisActive = true;
                        UcMDChartAccountStructureVM.VisInactive = false;
                        UCMDAgentListVM.AgentListStr = string.Empty;
                    }
                    break;
                case "FIRSTPAGE":
                    switch (FirstPageLocation) {
                        case MDChartGroupType.AccountMainStructureV2_Summary:
                            VisAccountStructure = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAccountStructure;
                            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                            UcMDChartAccountStructureVM.VisActive = false;
                            UcMDChartAccountStructureVM.VisInactive = false;
                            break;
                        case MDChartGroupType.AgentChange:
                            VisAgent = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAgentChange;
                            FirstPageLocation = MDChartGroupType.AgentChange;
                            break;
                        case MDChartGroupType.LocationSummary:
                            VisLocation = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtLocation;
                            FirstPageLocation = MDChartGroupType.LocationSummary;
                            break;
                        case MDChartGroupType.CurYearMthPlaceIn:
                            VisPlaceIn = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtPlaceIn;
                            FirstPageLocation = MDChartGroupType.CurYearMthPlaceIn;
                            break;
                        case MDChartGroupType.NoOfDays:
                            VisNoOfDays = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtGame;
                            FirstPageLocation = MDChartGroupType.NoOfDays;
                            break;
                        case MDChartGroupType.WorkingStatus:
                            VisRatio = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtWorkingStatus;
                            FirstPageLocation = MDChartGroupType.WorkingStatus;
                            break;
                        case MDChartGroupType.New_Credit:
                            VisCredit = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtNewCredit;
                            FirstPageLocation = MDChartGroupType.New_Credit;
                            break;
                        case MDChartGroupType.Product:
                            VisCredit = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtProduct;
                            FirstPageLocation = MDChartGroupType.Product;
                            break;
                        case MDChartGroupType.Appointment:
                            VisAppointment = true;
                            VisFirstPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAppointmentStatus;
                            FirstPageLocation = MDChartGroupType.Appointment;
                            break;


                    };

                    UCMDAgentListVM.AgentListStr = string.Empty;
                    break;
                case "SECONDPAGE":
                    switch (SecondPageLocation) {
                        case MDChartGroupType.AccountMainStructureV2_Active:
                            VisAccountStructure = true;
                            VisFirstPage = true;
                            VisSecondPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAccountStructure;
                            SecondPageName = Lang.typeStatus_A;
                            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                            SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Active;
                            UcMDChartAccountStructureVM.VisActive = true;
                            UcMDChartAccountStructureVM.VisInactive = false;
                            break;
                        case MDChartGroupType.AccountMainStructureV2_Inactive:
                            VisAccountStructure = true;
                            VisFirstPage = true;
                            VisSecondPage = true;
                            FirstPageName = "(" + (_spvm.UcList2VM.Title ?? "") + ")" + Lang.txtAccountStructure;
                            SecondPageName = Lang.typeStatus_I;
                            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                            SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Inactive;
                            UcMDChartAccountStructureVM.VisActive = false;
                            UcMDChartAccountStructureVM.VisInactive = true;
                            break;
                    }
                    break;

                case "AGENTCHANGE":
                    LoadAgentChange();
                    break;

                case "TRIP":
                    LoadTrip();
                    break;

                case "ACHIEVE":
                    LoadAchieveChart();
                    break;

                case "PLACEIN":
                    LoadPlaceIn();
                    break;

                case "MARKER":
                    LoadMarkerChart();
                    break;

                case "CONTACT":
                    LoadContactChart();
                    break;
                case "LOCATIONSUMMARY":
                case "LocationMacau":
                case "LocationPhilippines":
                case "LocationKorea":
                case "LocationAustralia":
                case "LocationVietnam":
                case "LocationCambodia":
                case "LocationForeign":
                    LoadLocation(pParam.ToString());
                    break;
                case "NOOFDAYS":
                    LoadNoOfDays();
                    break;
                case "RATIO":
                    LoadRatio();
                    break;
                case "PRODUCT":
                case "TotalRollingOperate":
                case "TotalRollingCNY":
                case "TotalRollingTel":
                    LoadProduct(pParam.ToString());
                    break;
                case "CREDIT":
                    LoadCredit();
                    break;
                case "BOOKINGRATIO":
                    LoadAppointment();
                    break;
                case "IOURtnRatio":
                    LoadIOURtnRatio(UcMDTeamListVM.SelectedDataSetTeam != null ? UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0 : 0);
                    break;
                case "DATING":
                    IsMeetingOrDinner = true;
                    LoadDating();
                    LoadAgentList();
                    break;
                case "DINING":
                    IsMeetingOrDinner = true;
                    LoadDining();
                    LoadAgentList();
                    break;
                case "TeamCnt":
                    LoadTeamGroupStructureChart("");
                    break;
                case "PlayerGrp":
                    LoadTeamGroupStructureChart("Play");
                    break;
                case "AgentGrp":
                    LoadTeamGroupStructureChart("Agent");
                    break;
                case "TeamCompare":
                    if (SelectedTeamList != null || SelectedTeamList.Count > 0)
                        LoadTeamCompare(SelectedTeamList);
                    else {
                        ShowMessage(DialogType.Warning, Lang.txtMsgChooseTeamOnList);
                    }
                    break;
                case "MemeberSpread":
                    LoadMemeberSpread();
                    break;

            }

            if (pParam.ToString() != "MAINCHART" && pParam.ToString() != "FIRSTPAGE" && pParam.ToString() != "SECONDPAGE")
                LoadAgentList();
        }

        void OnTeamListSelected(object pParam, EventArgs e) {
            GetMDTeamList_MDD_V2Result obj = pParam as GetMDTeamList_MDD_V2Result;
            MDChartGroupType currUC;
            if (VisSecondPage)
                currUC = SecondPageLocation;
            else
                currUC = FirstPageLocation;
            switch (currUC) {
                case MDChartGroupType.IOURtnRatio:
                    LoadIOURtnRatio(obj.wTeamRID ?? 0);
                    break;
            }
        }

        void OnShowCompareCommand(object sender, EventArgs e) {
            IsShowMemberDtl = true;
            LoadTeamMemberListUC();
        }

        private void CleanupChart() {
            if (_UcMDChartAccountStructureVM != null) {
                _UcMDChartAccountStructureVM.Cleanup();
            }

            if (_UcMDChartAgentChangeVM != null) {
                _UcMDChartAgentChangeVM.Cleanup();
            }

            if (_UCMDAgentTripListVM != null) {
                _UCMDAgentTripListVM.Cleanup();
            }

            if (_UcMDChartAchieveVM != null) {
                _UcMDChartAchieveVM.Cleanup();
            }

            if (_UcMDChartMarkerVM != null) {
                _UcMDChartMarkerVM.Cleanup();
            }

            if (_UcMDChartLocationVM != null) {
                _UcMDChartLocationVM.Cleanup();
            }

            if (_UCMDAgentListVM != null) {
                _UCMDAgentListVM.Cleanup();
            }

            if (_UcMDChartPlaceInVM != null) {
                _UcMDChartPlaceInVM.Cleanup();
            }

            if (_UcMDChartNoOfDaysVM != null) {
                _UcMDChartNoOfDaysVM.Cleanup();
            }
            if (_UcMDChartRatioVM != null) {
                _UcMDChartRatioVM.Cleanup();
            }
            if (_UcMDChartProductVM != null) {
                _UcMDChartProductVM.Cleanup();
            }

            if (_UcMDChartCreditVM != null) {
                _UcMDChartCreditVM.Cleanup();
            }
            if (_UcMDChartAppointmentVM != null) {
                _UcMDChartAppointmentVM.Cleanup();
            }
            if (_UcMDChartDiningVM != null) {
                _UcMDChartDiningVM.Cleanup();
            }
            if (_UcMDChartIOURtnRatioVM != null) {
                _UcMDChartIOURtnRatioVM.Cleanup();
            }

            if (_UcMDChartTeamCompareVM != null) {
                _UcMDChartTeamCompareVM.Cleanup();
            }
        }
        #endregion "private function"
    }
}
