using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.CRMDashboard;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Base.ViewModel.UserControls.CRMDashboard;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.UserControls.ViewModel;
using RollsMary.Marketing.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace RollsMary.Marketing.ViewModel {
    public class AccountDataAnalysisV2ViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcMDChartTopInfoVM != null && _UcMDChartTopInfoVM.UcDateVM != null) {
                _UcMDChartTopInfoVM.UcDateVM.PropertyChanged -= UcDateVM_PropertyChanged;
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
        private string __topMenuFunctionCd = "MARKETING_ACCOUNTDATAANALYSIS";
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

        private MDChartGroupType __thirdPageLocation = MDChartGroupType.AccountMainStructureV2_Active;
        public MDChartGroupType ThirdPageLocation {
            get { return __thirdPageLocation; }
            set { Set(() => ThirdPageLocation, ref __thirdPageLocation, value); }
        }

        private GetRole_ByRowIDResult _RoleResult;

        public GetRole_ByRowIDResult RoleResult {
            get { return _RoleResult; }
            set { Set(() => RoleResult, ref _RoleResult, value); }
        }

        private bool _IsMember = true;
        public bool IsMember {
            get { return _IsMember; }
            set {
                Set(() => IsMember, ref _IsMember, value);
            }
        }

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }


        private long __TeamRID = 0;
        public long TeamRID {
            get { return __TeamRID; }
            set { Set(() => TeamRID, ref __TeamRID, value); }
        }

        private long __UsrRID = LoginInfo.wUserRid ?? 0;
        public long UsrRID {
            get { return __UsrRID; }
            set { Set(() => UsrRID, ref __UsrRID, value); }
        }

        private string __firstPageTitle = "(" + LoginInfo.wCName + ")";
        public string FirstPageTitle {
            get { return __firstPageTitle; }
            set { Set(() => FirstPageTitle, ref __firstPageTitle, value); }
        }

        private bool _IsMeetingOrDinner = true;
        public bool IsMeetingOrDinner {
            get { return IsMember || VisAccountStructure || VisDating || VisDining || VisAchieve == Visibility.Visible || VisMarker == Visibility.Visible || VisPlaceIn || VisContact == Visibility.Visible || VisExcelPerfContact || VisNotStandardContact || VisReturnMCommSet || VisAppointDinner; }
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

        private string __thirdPageName;
        public string ThirdPageName {
            get { return __thirdPageName; }
            set { Set(() => ThirdPageName, ref __thirdPageName, value); }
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

        private bool __visThirdPage = false;
        public bool VisThirdPage {
            get { return __visThirdPage; }
            set { Set(() => VisThirdPage, ref __visThirdPage, value); }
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

        private bool __VisMenuBar = false;
        public bool VisMenuBar {
            get { return __VisMenuBar; }
            set { Set(() => VisMenuBar, ref __VisMenuBar, value); }
        }

        private bool __visExcelPerfContact = false;
        public bool VisExcelPerfContact {
            get { return __visExcelPerfContact; }
            set { Set(() => VisExcelPerfContact, ref __visExcelPerfContact, value); }
        }

        private bool __visNotStandardContact = false;
        public bool VisNotStandardContact {
            get { return __visNotStandardContact; }
            set { Set(() => VisNotStandardContact, ref __visNotStandardContact, value); }
        }

        private bool __visReturnMCommSet = false;
        public bool VisReturnMCommSet {
            get { return __visReturnMCommSet; }
            set { Set(() => VisReturnMCommSet, ref __visReturnMCommSet, value); }
        }

        private bool __visAppointDinner = false;
        public bool VisAppointDinner {
            get { return __visAppointDinner; }
            set { Set(() => VisAppointDinner, ref __visAppointDinner, value); }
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
            set {
                Set(() => IsShowChart, ref __IsShowChart, value);

                UCMDAgentListVM.SetViewSize(IsShowChart);
            }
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

        private bool __VisTeamMemberCompare = false;
        public bool VisTeamMemberCompare {
            get { return __VisTeamMemberCompare; }
            set { Set(() => VisTeamMemberCompare, ref __VisTeamMemberCompare, value); }
        }



        private bool __VisDining = false;
        public bool VisDining {
            get { return __VisDining; }
            set { Set(() => VisDining, ref __VisDining, value); }
        }

        private UcMDChartTopInfoV2ViewModel _UcMDChartTopInfoVM;
        public UcMDChartTopInfoV2ViewModel UcMDChartTopInfoVM {
            get {
                if (_UcMDChartTopInfoVM == null) {
                    _UcMDChartTopInfoVM = new UcMDChartTopInfoV2ViewModel() { };
                    //_UcMDChartTopInfoVM.UcDateVM.wYearMth = LoginInfo.wYearMth;
                    _UcMDChartTopInfoVM.UcDateVM.wYearMth = DateTime.Today.ToString("yyyyMM");
                    _UcMDChartTopInfoVM.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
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

        private UcMDChartReturnMCommSetViewModel _UcMDChartReturnMCommSet;
        public UcMDChartReturnMCommSetViewModel UcMDChartReturnMCommSet {
            get {
                if (_UcMDChartReturnMCommSet == null) {
                    _UcMDChartReturnMCommSet = new UcMDChartReturnMCommSetViewModel() { };
                    //_UcMDChartTopInfoVM.UcDateVM.wYearMth = LoginInfo.wYearMth;
                    //_UcMDChartReturnMCommSet.PropertyChanged += _UcMDChartTeamGroupStructureVM_PropertyChanged;
                }
                return _UcMDChartReturnMCommSet;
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
                    _UcMDTeamListVM.OnRowSelecting += OnTeamListSelected;
                    _UcMDTeamListVM.OnCompareButtonClick += OnShowPageCommand;
                    _UcMDTeamListVM.KPICommand = new RelayCommand<object>((param) => OnKPI_Command(param, null));
                }
                return _UcMDTeamListVM;
            }
        }

        private UcMDTeamMemberListViewModel _UcMDTeamMemberListVM;
        public UcMDTeamMemberListViewModel UcMDTeamMemberListVM {
            get {
                if (_UcMDTeamMemberListVM == null) {
                    _UcMDTeamMemberListVM = new UcMDTeamMemberListViewModel() { };
                    _UcMDTeamMemberListVM.OnCompareButtonClick += OnShowPageCommand;
                    _UcMDTeamMemberListVM.KPICommand = new RelayCommand<object>((param) => OnKPI_Command(param, null));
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
                        VisSearchPanel = System.Windows.Visibility.Visible
                    };
                    _UCMDAgentListVM.PropertyChanged += UCMDAgentListVM_PropertyChanged;
                }
                return _UCMDAgentListVM;
            }
        }

        //private UCMDAgentListV3ViewModel _UCMDAgentListVM;
        //public UCMDAgentListV3ViewModel UCMDAgentListVM {
        //    get {
        //        if (_UCMDAgentListVM == null) {
        //            _UCMDAgentListVM = new UCMDAgentListV3ViewModel() {
        //                VisSearchPanel = System.Windows.Visibility.Visible
        //            };
        //            _UCMDAgentListVM.PropertyChanged += UCMDAgentListVM_PropertyChanged;
        //        }
        //        return _UCMDAgentListVM;
        //    }
        //}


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
                //if (_UcMDChartIOURtnRatioVM == null) {
                //    _UcMDChartIOURtnRatioVM = new UcMDChartIOURtnRatioViewModel();
                //}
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

        private UcMDChartTeamMemberCompareViewModel _UcMDChartTeamMemberCompareVM;
        public UcMDChartTeamMemberCompareViewModel UcMDChartTeamMemberCompareVM {
            get {
                if (_UcMDChartTeamMemberCompareVM == null) {
                    _UcMDChartTeamMemberCompareVM = new UcMDChartTeamMemberCompareViewModel();
                }
                return _UcMDChartTeamMemberCompareVM;
            }
            set { Set(() => UcMDChartTeamMemberCompareVM, ref _UcMDChartTeamMemberCompareVM, value); }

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

        private UcMDChartExcelPerformanceViewModel _UcMDChartExcelPerformanceVM;
        public UcMDChartExcelPerformanceViewModel UcMDChartExcelPerformanceVM {
            get {
                if (_UcMDChartExcelPerformanceVM == null) {
                    _UcMDChartExcelPerformanceVM = new UcMDChartExcelPerformanceViewModel();
                }
                return _UcMDChartExcelPerformanceVM;
            }
            set { Set(() => UcMDChartExcelPerformanceVM, ref _UcMDChartExcelPerformanceVM, value); }
        }

        private UcMDChartNotStandardViewModel _UcMDChartNotStandardVM;
        public UcMDChartNotStandardViewModel UcMDChartNotStandardVM {
            get {
                if (_UcMDChartNotStandardVM == null) {
                    _UcMDChartNotStandardVM = new UcMDChartNotStandardViewModel();
                }
                return _UcMDChartNotStandardVM;
            }
            set { Set(() => UcMDChartNotStandardVM, ref _UcMDChartNotStandardVM, value); }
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

        private UcMDChartReturnMCommSetViewModel _UcMDChartReturnMCommSetVM;
        public UcMDChartReturnMCommSetViewModel UcMDChartReturnMCommSetVM {
            get {
                if (_UcMDChartReturnMCommSetVM == null && __crmBarV2_OnOff) {
                    _UcMDChartReturnMCommSetVM = new UcMDChartReturnMCommSetViewModel();
                }
                return _UcMDChartReturnMCommSetVM;
            }
            set { Set(() => UcMDChartReturnMCommSetVM, ref _UcMDChartReturnMCommSetVM, value); }
        }

        private UcMDChartAppointDinnerViewModel _UcMDChartAppointDinnerVM;
        public UcMDChartAppointDinnerViewModel UcMDChartAppointDinnerVM {
            get {
                if (_UcMDChartAppointDinnerVM == null && __crmBarV2_OnOff) {
                    _UcMDChartAppointDinnerVM = new UcMDChartAppointDinnerViewModel();
                }
                return _UcMDChartAppointDinnerVM;
            }
            set { Set(() => UcMDChartAppointDinnerVM, ref _UcMDChartAppointDinnerVM, value); }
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

        private List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> __MeetingList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> MeetingList {
            get {
                if (__MeetingList == null) __MeetingList = new List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>();
                return __MeetingList;
            }
            set { Set(() => MeetingList, ref __MeetingList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> __DinnerList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> DinnerList {
            get {
                if (__DinnerList == null) __DinnerList = new List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>();
                return __DinnerList;
            }
            set { Set(() => DinnerList, ref __DinnerList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> __ReturnMCommissionList;
        public List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> ReturnMCommissionList {
            get { return __ReturnMCommissionList; }
            set { Set(() => ReturnMCommissionList, ref __ReturnMCommissionList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> __ReturnMCommissionIOURTNRatioList;
        public List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> ReturnMCommissionIOURTNRatioList {
            get { return __ReturnMCommissionIOURTNRatioList; }
            set { Set(() => ReturnMCommissionIOURTNRatioList, ref __ReturnMCommissionIOURTNRatioList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> __AppointDinnerList;
        public List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> AppointDinnerList {
            get { return __AppointDinnerList; }
            set { Set(() => AppointDinnerList, ref __AppointDinnerList, value); }
        }


        private List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> __ContactList;
        public List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> ContactList {
            get {
                if (__ContactList == null) __ContactList = new List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult>();
                return __ContactList;
            }
            set { Set(() => ContactList, ref __ContactList, value); }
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

        private string __originalRole;
        public string OriginalRole {
            get { return __originalRole; }
            set { Set(() => OriginalRole, ref __originalRole, value); }
        }

        private long __originalTeamRID;
        public long OriginalTeamRID {
            get { return __originalTeamRID; }
            set { Set(() => OriginalTeamRID, ref __originalTeamRID, value); }
        }

        private long __originalUsrRID;
        public long OriginalUsrRID {
            get { return __originalUsrRID; }
            set { Set(() => OriginalUsrRID, ref __originalUsrRID, value); }
        }

        private bool __isSetOriginalInfo = true;
        public bool IsSetOriginalInfo {
            get { return __isSetOriginalInfo; }
            set { Set(() => IsSetOriginalInfo, ref __isSetOriginalInfo, value); }
        }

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

            //UsrRID = 1000002989;
            //TeamRID = 10000000010039;
            //IsMember = false;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Task.WaitAll(Task.Run(async () => await GetTeamList())); // GetTeamList MUST RUN FIRST, CAN'T BE ASYNC
                                                                     //UcMDChartTopInfoVM.UcDateVM.wYearMth = LoginInfo.wYearMth;

            Run_Base_Command(CommandLst.SearchCommand);

            LoadRegisterData();
            ShowCRMRightBar = false;
            UcMDChartTopInfoVM.OnTopbarPartClicked += OnShowPageCommand;

            IsMeetingOrDinner = IsMember = UcMDChartTopInfoVM.IsMember;

            if (!IsMember) {
                TeamRID = 0;
            }

            SetOriginalInfo();

            UCMDAgentListVM.SearchPanelVM.AddControl("UC_AGENT", "");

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
            ResetUI();

            var _taskA = Task.Run(() => LoadTopInfoData());
            var _taskB = Task.Run(() => LoadAgentList());
            var _taskC = Task.Run(() => LoadTeamList());
            var _taskD = Task.Run(() => LoadAccountStructure());

            LoadinitDating();
            LoadInitDining();
            LoadinitManageContact();
            LoadInitReturnMComm();
            LoadInitAppointDinner();
        }

        private async Task LoadInitReturnMComm() {

            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrRID,
                pYearMonth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };

            try {
                UcMDChartTopInfoVM.ReturnMCommBusy = true;

                GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Top_MarkerCommAsync(__request);

                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    UcMDChartTopInfoVM.wCurYearMthReturnComm = _u.wLst.Select(s => s.wCurYearMthReturnComm).FirstOrDefault() ?? 0;
                    UcMDChartTopInfoVM.wOutstandingComm = _u.wLst.Select(s => s.wOutstandingComm).FirstOrDefault() ?? 0;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartTopInfoVM.ReturnMCommBusy = false;
            }

            MarketingService.GetRoleFunctionList_ByFunctionCdRt rt = new MarketingService.GetRoleFunctionList_ByFunctionCdRt() { pCompNo = LoginInfo.wCompNo, pLineGrp = LoginInfo.wLineGrp, bCageCodeIn = LoginInfo.wCageCodeIn, pFunctionCd = __topMenuFunctionCd };
            try {
                MarketingService.GetRoleFunctionList_ByFunctionCdRp _rpRf = await __repository.GetRoleFunctionList_ByFunctionCdAsync(rt);
                if (_rpRf.msg == "OK" && _rpRf.wLst != null && _rpRf.wLst.Count() > 0) {
                    VisMenuBar = true;
                } else {
                    VisMenuBar = false;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {

            }
        }



        private async Task LoadinitManageContact() {
            string _completeStr = string.Empty;
            string _incompleteStr = string.Empty;

            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrRID,
                pYearMonth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };


            try {
                UcMDChartTopInfoVM.ManageContactBusy = true;

                GetMD_AgentDataAnalysis_V2_Manage_ContactRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_ContactAsync(__request);


                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {

                    ContactList = _u.wLst.ToList();

                    _completeStr = string.Join(",", _u.wLst.ToList().Where(x => x.wMDContactCategory == "EXCELPERFCONTACT" && x.wHasContact == "Y" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());
                    _incompleteStr = string.Join(",", _u.wLst.ToList().Where(x => x.wMDContactCategory == "EXCELPERFCONTACT" && x.wHasContact == "N" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());

                    this.UcMDChartTopInfoVM.wExcelPerformance_Complete = _completeStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();
                    this.UcMDChartTopInfoVM.wExcelPerformance_Incomplete = _incompleteStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();

                    _completeStr = string.Empty;
                    _incompleteStr = string.Empty;

                    _completeStr = string.Join(",", _u.wLst.ToList().Where(x => x.wMDContactCategory == "NOTSTANDARDCONTACT" && x.wHasContact == "Y" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());
                    _incompleteStr = string.Join(",", _u.wLst.ToList().Where(x => x.wMDContactCategory == "NOTSTANDARDCONTACT" && x.wHasContact == "N" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());

                    this.UcMDChartTopInfoVM.wNotStandard_Complete = _completeStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();
                    this.UcMDChartTopInfoVM.wNotStandard_Incomplete = _incompleteStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();

                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartTopInfoVM.ManageContactBusy = false;
            }
        }



        private async Task LoadinitDating() {

            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrRID,
                pYearMonth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };


            try {
                UcMDChartTopInfoVM.MeetingBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(__request);


                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {

                    MeetingList = _u.wLst.ToList();

                    //AgentList ToolTips
                    foreach (var item in _u.wLst.ToList()) {
                        UCMDAgentListVM.DatingDataLst.Add(new Base.BaseService.GetMD_AgentDataAnalysis_V2_Manage_MeetingResult {
                            wSeqNo = item.wSeqNo,
                            wFirstGroupCode = item.wFirstGroupCode,
                            wFirstGroupName = item.wFirstGroupName,
                            wGroupAgentCnt = item.wGroupAgentCnt,
                            wGroupAgentList = item.wGroupAgentList,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupOtherAgentList = item.wGroupOtherAgentList,
                            wGroupOtherAmtHKD = item.wGroupOtherAmtHKD,
                            wGroupOtherCnt = item.wGroupOtherCnt,
                            wGroupType = item.wGroupType,
                            wSecondGroupCode = item.wSecondGroupCode,
                            wSecondGroupName = item.wSecondGroupName
                        });
                    }

                    //top bar count
                    //this.UcMDChartTopInfoVM.wMeeting_Complete = _u.wLst.ToList()
                    //                                                 .Where(x => x.wSecondGroupCode == "Y")
                    //                                                 .Select(x => x.wGroupAgentCnt).Sum() ?? 0;
                    //this.UcMDChartTopInfoVM.wMeeting_Incomplete = _u.wLst.ToList()
                    //                                                 .Where(x => x.wSecondGroupCode == "N")
                    //                                                 .Select(x => x.wGroupAgentCnt).Sum() ?? 0;

                    string _completeStr = string.Join(",", _u.wLst.ToList().Where(x => x.wSecondGroupCode == "Y" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());
                    string _incompleteStr = string.Join(",", _u.wLst.ToList().Where(x => x.wSecondGroupCode == "N" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());

                    this.UcMDChartTopInfoVM.wMeeting_Complete = _completeStr.Split(',').ToList().ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();
                    this.UcMDChartTopInfoVM.wMeeting_Incomplete = _incompleteStr.Split(',').ToList().ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();

                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartTopInfoVM.MeetingBusy = false;
            }
        }


        private async Task LoadInitReturnMCommission(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            //testing data
            //GetMD_AgentDataAnalysis_V2_MarkerCommRt __request = new GetMD_AgentDataAnalysis_V2_MarkerCommRt() {
            //    pUsrRid = 0,
            //    pYearMth = "201802",
            //    pLineGrp = "",
            //    pRole = "LEADER",
            //    pTeamRID = 0
            //};
            GetMD_AgentDataAnalysis_V2_MarkerCommRt __request = new GetMD_AgentDataAnalysis_V2_MarkerCommRt() {
                pUsrRid = pUsrRid,
                pYearMth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID
            };
            try {
                UcMDChartTopInfoVM.DinningBusy = true;
                GetMD_AgentDataAnalysis_V2_MarkerCommRp _u = await __repository.GetMD_AgentDataAnalysis_V2_MarkerComm(__request);
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    ReturnMCommissionList = _u.wLst.ToList();
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartReturnMCommSetVM.IsBusy = false;
            }
        }

        private async Task LoadReturnMCommission_IOURTNRatio(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            ReturnMCommissionIOURTNRatioList = new List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult>();
            //testing data
            //GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
            //    pUsrRid = 0,
            //    pYearMonth = "201510",
            //    pLineGrp = "",
            //    pRole = "LEADER",
            //    pTeamRID = 0
            //};

            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID
            };
            try {
                //UcMDChartTopInfoVM.DinningBusy = true;
                GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp _u = await __repository.GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioAsync(__request);
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    ReturnMCommissionIOURTNRatioList = _u.wLst.ToList();
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                //UcMDChartReturnMCommSetVM.IsBusy = false;
            }
        }

        private async Task LoadInitAppointDinner() {
            AppointDinnerList = new List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult>();
            //testing data
            //GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
            //    pUsrRid = 0,
            //    pYearMonth = "201510",
            //    pLineGrp = "",
            //    pRole = "LEADER",
            //    pTeamRID = 0
            //};

            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrRID,
                pYearMonth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };



            try {
                //UcMDChartTopInfoVM.DinningBusy = true;
                GetMD_AgentDataAnalysis_V2_AppointDinnerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_AppointDinnerAsync(__request);
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    AppointDinnerList = _u.wLst.ToList();

                    this.UcMDChartTopInfoVM.wAppointDinner_Complete = AppointDinnerList.Where(a => a.wGroupCode == Enum.GetName(typeof(MDChartAppointDinner), 0)).Select(a => a.wGroupAgentCnt).FirstOrDefault();
                    this.UcMDChartTopInfoVM.wAppointDinner_Incomplete = AppointDinnerList.Where(a => a.wGroupCode == Enum.GetName(typeof(MDChartAppointDinner), 1)).Select(a => a.wGroupAgentCnt).FirstOrDefault();
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                //UcMDChartReturnMCommSetVM.IsBusy = false;
            }
        }


        private async Task LoadInitDining() {
            GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = UsrRID,
                pYearMonth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                pLineGrp = LoginInfo.wLineGrp,
                pRole = Role,
                pTeamRID = TeamRID
            };


            try {
                UcMDChartTopInfoVM.DinningBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(__request);

                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {

                    DinnerList = _u.wLst.ToList();

                    //Agent List ToolTips
                    foreach (var item in _u.wLst.ToList()) {
                        UCMDAgentListVM.DinnerDataLst.Add(new Base.BaseService.GetMD_AgentDataAnalysis_V2_Manage_DinnerResult {
                            wSeqNo = item.wSeqNo,
                            wFirstGroupCode = item.wFirstGroupCode,
                            wFirstGroupName = item.wFirstGroupName,
                            wGroupAgentCnt = item.wGroupAgentCnt,
                            wGroupAgentList = item.wGroupAgentList,
                            wGroupAmtHKD = item.wGroupAmtHKD,
                            wGroupOtherAgentList = item.wGroupOtherAgentList,
                            wGroupOtherAmtHKD = item.wGroupOtherAmtHKD,
                            wGroupOtherCnt = item.wGroupOtherCnt,
                            wGroupType = item.wGroupType,
                            wSecondGroupCode = item.wSecondGroupCode,
                            wSecondGroupName = item.wSecondGroupName
                        });
                    }

                    //Top Bar Data
                    //this.UcMDChartTopInfoVM.wDinner_Complete = _u.wLst.ToList()
                    //                                                 .Where(x => x.wSecondGroupCode == "Y")
                    //                                                 .Select(x => x.wGroupAgentCnt).Sum() ?? 0;
                    //this.UcMDChartTopInfoVM.wDinner_Incomplete = _u.wLst.ToList()
                    //                                                 .Where(x => x.wSecondGroupCode == "N")
                    //                                                 .Select(x => x.wGroupAgentCnt).Sum() ?? 0;

                    string _completeStr = string.Join(",", _u.wLst.ToList().Where(x => x.wSecondGroupCode == "Y" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());
                    string _incompleteStr = string.Join(",", _u.wLst.ToList().Where(x => x.wSecondGroupCode == "N" && !string.IsNullOrEmpty(x.wGroupAgentList)).Select(x => x.wGroupAgentList).ToList());

                    this.UcMDChartTopInfoVM.wDinner_Complete = _completeStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();
                    this.UcMDChartTopInfoVM.wDinner_Incomplete = _incompleteStr.Split(',').ToList().Where(x => !string.IsNullOrEmpty(x)).Distinct().Count();

                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartTopInfoVM.DinningBusy = false;
            }
        }

        private void LoadTopInfoData() {

            UcMDChartTopInfoVM.pYearMth = (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "";
            UcMDChartTopInfoVM.UsrID = UsrRID;
            UcMDChartTopInfoVM.Role = Role;
            UcMDChartTopInfoVM.TeamRID = TeamRID;
            UcMDChartTopInfoVM.IsMember = IsMember;
            //UcMDChartTopInfoVM.PreLoad();
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcMDChartTopInfoVM.PreLoad(); });
        }

        private void LoadAccountStructure() {

            VisAccountStructure = true;
            VisFirstPage = true;
            VisSecondPage = true;
            FirstPageName = FirstPageTitle + Lang.txtAccountStructure;
            SecondPageName = Lang.typeStatus_A;
            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
            SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Active;

            UcMDChartAccountStructureVM = new UcMDChartAccountStructureViewModel();
            UcMDChartAccountStructureVM.VisActive = true;
            UcMDChartAccountStructureVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);

            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcMDChartAccountStructureVM.LoadData(); });

            UCMDAgentListVM.Title = GetAgentListTitle("ACCOUNTSTRUCTURE");
            IsMeetingOrDinner = true;
        }

        private void LoadAgentChange() {

            VisAgent = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtAgentChange;
            FirstPageLocation = MDChartGroupType.AgentChange;

            UcMDChartAgentChangeVM = new UcMDChartAgentChangeViewModel();
            UcMDChartAgentChangeVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartAgentChangeVM.LoadData();
        }

        private void LoadAgentList() {
            string _sort = "DEFAULT";


            //UCMDAgentListVM.SearchPanelVM.ClearControl();
            //UCMDAgentListVM.SearchPanelVM.AddControl("UC_AGENT", "");
            //UCMDAgentListVM.UsrID = UsrRID.ToString();
            //UCMDAgentListVM.YearMth = UcMDChartTopInfoVM.UcDateVM.wYearMth;
            //UCMDAgentListVM.Role = Role;
            //UCMDAgentListVM.TeamRID = TeamRID;
            //UCMDAgentListVM.Sort = _sort;
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () {
                UCMDAgentListVM.SearchPanelVM.ClearControl();
                UCMDAgentListVM.SearchPanelVM.AddControl("UC_AGENT", "");
                UCMDAgentListVM.UsrID = UsrRID.ToString();
                UCMDAgentListVM.YearMth = UcMDChartTopInfoVM.UcDateVM.wYearMth;
                UCMDAgentListVM.Role = Role;
                UCMDAgentListVM.TeamRID = TeamRID;
                UCMDAgentListVM.Sort = _sort;
                UCMDAgentListVM.SearchLstCommand.Execute(null);
            });
            //UCMDAgentListVM.SearchLstCommand.Execute(null);
            // UCMDAgentListVM.AgentListForMeetingAndDinner = string.Empty;
        }

        void LoadTeamList() {
            string _sort = "DEFAULT";

            UcMDTeamListVM.SearchPanelVM.ClearControl();
            UcMDTeamListVM.UsrID = UsrRID;
            UcMDTeamListVM.YearMth = UcMDChartTopInfoVM.UcDateVM.wYearMth;
            UcMDTeamListVM.Role = Role;
            UcMDTeamListVM.Sort = _sort;
            UcMDTeamListVM.TeamRID = TeamRID;
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcMDTeamListVM.SearchLstCommand.Execute(null); });
            //UcMDTeamListVM.SearchLstCommand.Execute(null);
        }

        void LoadTeamMemberListUC() {
            string _sort = "DEFAULT";

            UcMDTeamMemberListVM.SearchPanelVM.ClearControl();
            UcMDTeamMemberListVM.UsrID = UsrRID.ToString();
            UcMDTeamMemberListVM.YearMth = UcMDChartTopInfoVM.UcDateVM.wYearMth;
            UcMDTeamMemberListVM.Role = Role;
            UcMDTeamMemberListVM.TeamId = UcMDChartTeamGroupStructureVM.SelectedTeamID;
            UcMDTeamMemberListVM.Sort = _sort;
            UcMDTeamMemberListVM.SearchLstCommand.Execute(null);
        }

        private async void LoadLocation(string pGroupType) {

            VisLocation = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtLocation;
            FirstPageLocation = MDChartGroupType.LocationSummary;

            UcMDChartLocationVM = new UcMDChartLocationViewModel();
            UcMDChartLocationVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UCMDAgentListVM.IsBusy = true;
            if (pGroupType == MDChartGroupType.LocationSummary.ToString().ToUpper()) {
                List<string> agentList = new List<string>();
                UCMDAgentListVM.AgentListStr = await UcMDChartLocationVM.LoadDataAsync(pGroupType, agentList);
            } else {
                UCMDAgentListVM.Title = GetAgentListTitle(pGroupType);
                await UcMDChartLocationVM.LoadData(pGroupType);
            }
            UCMDAgentListVM.IsBusy = false;
        }

        private void LoadRatio() {

            VisRatio = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.wShareRate;
            FirstPageLocation = MDChartGroupType.WorkingStatus;

            UcMDChartRatioVM = new UcMDChartRatioViewModel();
            UcMDChartRatioVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartRatioVM.LoadData();
        }

        private async void LoadProduct(string pGroupType) {

            VisProduct = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtMDChartGroupType_Product;
            FirstPageLocation = MDChartGroupType.Product;

            UcMDChartProductVM = new UcMDChartProductViewModel();
            UcMDChartProductVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            if (pGroupType != "PRODUCT")
                UCMDAgentListVM.Title = GetAgentListTitle(pGroupType);
            UCMDAgentListVM.IsBusy = true;
            await UcMDChartProductVM.LoadData(pGroupType);
            UCMDAgentListVM.IsBusy = false;
        }

        private void LoadCredit() {

            VisCredit = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtNewCredit;
            FirstPageLocation = MDChartGroupType.New_Credit;

            UcMDChartCreditVM = new UcMDChartCreditViewModel();
            UcMDChartCreditVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartCreditVM.LoadData();
        }

        private void LoadAppointment() {

            VisAppointment = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtAppointmentStatus;
            FirstPageLocation = MDChartGroupType.Appointment;

            UcMDChartAppointmentVM = new UcMDChartAppointmentViewModel();
            UcMDChartAppointmentVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartAppointmentVM.LoadData();
        }

        private void LoadIOURtnRatio(long teamId) {

            long _TeamId = teamId;
            VisIOURtnRatio = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtIOURtnRatio;
            FirstPageLocation = MDChartGroupType.IOURtnRatio;

            UcMDChartIOURtnRatioVM = new UcMDChartIOURtnRatioViewModel();

            if (UcMDTeamListVM.SelectedDataSetTeam != null) _TeamId = UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0;



            UcMDChartIOURtnRatioVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, Role
                                        , _TeamId);
            UcMDChartIOURtnRatioVM.LoadData();
        }

        private void LoadTeamGroupStructureChart(string pType) {

            VisTeamStructure = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;


            UcMDChartTeamGroupStructureVM.TeamRID = TeamRID;
            UcMDChartTeamGroupStructureVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, pType);
            UcMDChartTeamGroupStructureVM.LoadData();


        }

        private void LoadMemeberSpread() {


            VisMemberSpread = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;
            VisSecondPage = true;
            SecondPageName = FirstPageTitle + Lang.txtMemberSpread;
            SecondPageLocation = MDChartGroupType.MemberSpread;





            UcMDChartMemberSpreadVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, Role, UcMDChartTeamGroupStructureVM.SelectedTeamID
                                        );

            UcMDChartMemberSpreadVM.LoadData();

        }

        private void LoadTeamCompare(List<GetMDTeamList_MDD_V2Result> pList) {

            long _TeamId = 0;
            VisTeamCompare = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;
            VisSecondPage = true;
            SecondPageName = FirstPageTitle + Lang.txtMDChartTeam;
            SecondPageLocation = MDChartGroupType.TeamCompare;




            UcMDChartTeamCompareVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "",
                                        LoginInfo.wLineGrp, Role
                                        , _TeamId, pList);

            UcMDChartTeamCompareVM.LoadData();

        }

        private void LoadTeamMemberCompare() {


            VisTeamMemberCompare = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
            FirstPageLocation = MDChartGroupType.TeamStructure;
            VisSecondPage = true;
            SecondPageName = FirstPageTitle + Lang.txtMemberSpread;
            SecondPageLocation = MDChartGroupType.MemberSpread;
            VisThirdPage = true;
            ThirdPageName = FirstPageTitle + Lang.txtTeamMemberCompare;
            ThirdPageLocation = MDChartGroupType.TeamMemberCompare;

            UcMDChartTeamMemberCompareVM.SelectedTeamLst = UcMDTeamMemberListVM.DataSet_TeamMemberLst_FULL.Where(x => x.wIsChecked == true).ToList();
            UcMDChartTeamMemberCompareVM.LoadData();

        }

        private void LoadPlaceIn() {

            VisPlaceIn = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtPlaceIn;
            FirstPageLocation = MDChartGroupType.CurYearMthPlaceIn;


            UcMDChartPlaceInVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartPlaceInVM.LoadData();
            UCMDAgentListVM.Title = Lang.txtAgentLst;
            IsMeetingOrDinner = true;
        }

        private void LoadNoOfDays() {

            VisNoOfDays = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtNumOfDay;
            FirstPageLocation = MDChartGroupType.NoOfDays;


            UcMDChartNoOfDaysVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartNoOfDaysVM.LoadData();
        }

        private async void LoadExcelPerfContact() {
            string _agentList;
            VisExcelPerfContact = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtExcelPerfContact;
            FirstPageLocation = MDChartGroupType.ExcelPerfContactSummary;

            UcMDChartExcelPerformanceVM = new UcMDChartExcelPerformanceViewModel();

            try {
                UcMDChartExcelPerformanceVM.IsBusy = true;
                await LoadinitManageContact();

                UcMDChartExcelPerformanceVM.LoadData(this.ContactList.Where(x => x.wMDContactCategory == "EXCELPERFCONTACT").ToList());

                if (UcMDChartExcelPerformanceVM.ResultList != null && UcMDChartExcelPerformanceVM.ResultList.Count > 0) {
                    _agentList = UcMDChartExcelPerformanceVM.ResultList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListStr = _agentList;
                    UCMDAgentListVM.Title = Lang.txtAgentLst;
                    IsMeetingOrDinner = true;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartExcelPerformanceVM.IsBusy = false;
            }
        }

        private async void LoadNotStandardContact() {
            string _agentList;
            VisNotStandardContact = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtNotStandardContact;
            FirstPageLocation = MDChartGroupType.NotStandardContactSummary;

            UcMDChartNotStandardVM = new UcMDChartNotStandardViewModel();

            try {
                UcMDChartNotStandardVM.IsBusy = true;
                await LoadinitManageContact();

                UcMDChartNotStandardVM.LoadData(this.ContactList.Where(x => x.wMDContactCategory == "NOTSTANDARDCONTACT").ToList());

                if (UcMDChartNotStandardVM.ResultList != null && UcMDChartNotStandardVM.ResultList.Count > 0) {
                    _agentList = UcMDChartNotStandardVM.ResultList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListStr = _agentList;
                    UCMDAgentListVM.Title = Lang.txtAgentLst;
                    IsMeetingOrDinner = true;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartNotStandardVM.IsBusy = false;
            }
        }

        private async void LoadReturnMCommission() {
            string _agentList;
            VisReturnMCommSet = true;

            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtRepayMarkerCommissionRate;
            FirstPageLocation = MDChartGroupType.ReturnMCommSet_Year;

            // VisSecondPage = true;
            //SecondPageName = Lang.typeStatus_A;
            //  SecondPageLocation = MDChartGroupType.ReturnMCommSet_Month;
            // UcMDChartReturnMCommSetVM = new UcMDChartReturnMCommSetViewModel();
            UcMDChartReturnMCommSetVM.VisActive = true;

            try {
                UcMDChartReturnMCommSetVM.IsBusy = true;
                //UcMDChartReturnMCommSetVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
                var _task1 = LoadInitReturnMCommission(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
                var _task2 = LoadReturnMCommission_IOURTNRatio(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);

                await Task.WhenAll(_task1, _task2);

                UcMDChartReturnMCommSetVM.LoadData(ReturnMCommissionList);
                UcMDChartReturnMCommSetVM.LoadData_IOURTNRatio(ReturnMCommissionIOURTNRatioList);

                if (UcMDChartReturnMCommSetVM.ResultList != null && UcMDChartReturnMCommSetVM.ResultList.Count > 0) {
                    _agentList = UcMDChartReturnMCommSetVM.ResultList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList += UcMDChartReturnMCommSetVM.IOURTNRatioList.Count == 0 ? "" : ("," + UcMDChartReturnMCommSetVM.IOURTNRatioList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty);

                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListStr = _agentList;
                    UCMDAgentListVM.Title = Lang.txtRepayMarkerCommissionRate;


                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartReturnMCommSetVM.IsBusy = false;
            }
        }

        private async void LoadAppointDinner() {
            string _agentList;
            VisAppointDinner = true;

            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtAppointDinner;
            FirstPageLocation = MDChartGroupType.APPOINTDINNER;

            // VisSecondPage = true;
            //SecondPageName = Lang.typeStatus_A;
            //  SecondPageLocation = MDChartGroupType.ReturnMCommSet_Month;
            // UcMDChartReturnMCommSetVM = new UcMDChartReturnMCommSetViewModel();
            UcMDChartAppointDinnerVM.VisActive = true;

            try {
                UcMDChartAppointDinnerVM.IsBusy = true;
                await LoadInitAppointDinner();

                UcMDChartAppointDinnerVM.LoadData(AppointDinnerList);

                if (UcMDChartAppointDinnerVM.ResultList != null && UcMDChartAppointDinnerVM.ResultList.Count > 0) {
                    _agentList = UcMDChartAppointDinnerVM.ResultList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;

                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListStr = _agentList;
                    UCMDAgentListVM.Title = Lang.txtAppointDinnerOverview;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartAppointDinnerVM.IsBusy = false;
            }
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
                    pUsrId = UsrRID.ToString()
                };

                GetTeamListByUsrIdRp _rp = await __repository.GetTeamListByUsrId(_rt);

                //_lst.Add(new Option() { Title = Lang.btnSelAll, Key = "0", wDescr = "" });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TeamList = _rp.wLst.ToList<GetTeamListByUsrIdResult>();
                        Role = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wRole).FirstOrDefault();
                        IsMember = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wRole).FirstOrDefault() == "MEMBER";
                        if (IsMember) {
                            TeamRID = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wTeamRID).FirstOrDefault();
                        } else {
                            TeamRID = 0;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (TeamList != null && TeamList.Count() > 0) {
                Role = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wRole).FirstOrDefault();
                IsMember = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wRole).FirstOrDefault() == "MEMBER";
                if (IsMember) {
                    TeamRID = TeamList.Where(q => q.wYearMth == UcMDChartTopInfoVM.UcDateVM.wYearMth).Select(s => s.wTeamRID).FirstOrDefault();
                } else {
                    TeamRID = 0;
                }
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

            if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Month")) {
                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Month_0")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Month_0", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn.Substring(0, 4) + "年" + _rtn.Substring(4, 2) + "月";
                }

                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Month_1")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Month_1", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn.Substring(0, 4) + "年" + _rtn.Substring(4, 2) + "月";
                }
                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Month_2")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Month_2", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn.Substring(0, 4) + "年" + _rtn.Substring(4, 2) + "月";
                }
            }

            if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Year")) {
                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Year_0")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Year_0", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn + "年";
                }

                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Year_1")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Year_1", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn + "年";
                }
                if (wGroupTypeCode.Contains("MDChartReturnMCommSet_Year_2")) {
                    _rtn = wGroupTypeCode.Replace("MDChartReturnMCommSet_Year_2", "");
                    return Lang.txtRepayMarkerCommissionRate + " - " + _rtn + "年";
                }
            }

            if (wGroupTypeCode.Contains("RETURNMCOMM_IOURTNRATIO")) {
                return Lang.txtThisMonthReturnMComm;
            }


            switch (wGroupTypeCode) {
                case "ACCOUNTSTRUCTURE":
                    _rtn = Lang.txtAgentLst;
                    break;
                case "Account_Main_Structure_SummaryV2_Active":
                    _rtn = Lang.txtAgentList_Active;
                    break;
                case "Account_Main_Structure_SummaryV2_Inactive":
                case "AccountMainStructureV2_Inactive_INACTIVE":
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
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_CREDIT_INACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_Credit_InActive;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_CREDIT_ACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_Credit_Active;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_NOCREDIT_ACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_NoCredit_Active;
                    break;
                case "AccountMainStructureV2_Active_BOSS_SPECIAL_NOCREDIT_INACTIVE":
                    _rtn = Lang.txtAgentList_Boss_Special_NoCredit_InActive;
                    break;
                case "AccountMainStructureV2_Active_BLACKLIST":
                    _rtn = Lang.txtAgentList_BlackList;
                    break;
                case "AccountMainStructureV2_Active_INACTIVE":
                    _rtn = Lang.txtAgentList_Inactive;
                    break;
                case "AccountMainStructureV2_Inactive_INACTIVE_NORETURN":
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
                case "TotalRollingTel":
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
                case "NoOfDays_NOTINPLACE":
                    _rtn = Lang.txtNotPlaceIn;
                    break;
                case "NoOfDays_YESINPLACE":
                    _rtn = Lang.txtYesPlaceIn;
                    break;
                case "Area_MACAU":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtMacau;
                    break;
                case "Area_FOREIGN":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtForeign;
                    break;
                case "Area_PHILIPPINES":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtPhilippines;
                    break;
                case "Area_MANILA":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtManila;
                    break;
                case "Area_KOREA":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtKorea;
                    break;
                case "Area_AUSTRALIA":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtAustralia;
                    break;
                case "Area_VIETNAM":
                    _rtn = Lang.txtMDChartGroupType_Area + "-" + Lang.txtVietnam;
                    break;
                case "Product_PRODUCT_ROLLING_A":
                    _rtn = Lang.txtProductSpread + "-" + Lang.txtChipTypeA;
                    break;
                case "Product_PRODUCT_ROLLING_CNY":
                    _rtn = Lang.txtProductSpread + "-" + Lang.txtCNY;
                    break;
                case "Product_PRODUCT_ROLLING_TEL":
                    _rtn = Lang.txtProductSpread + "-" + Lang.global_txtCustTelB;
                    break;
                case "Product_PRODUCT_ROLLING_B":
                    _rtn = Lang.txtProductSpread + "-" + Lang.txtBRolling;
                    break;
                case "Product_PRODUCT_ROLLING_OP":
                    _rtn = Lang.txtProductSpread + "-" + Lang.txtOperate;
                    break;
                case "RollingCashAndMarker_ROLLINGCASHANDMARKER_CASH":
                    _rtn = Lang.txtMDChartGroupType_RollingCash + "-" + Lang.txtCash;
                    break;
                case "RollingCashAndMarker_ROLLINGCASHANDMARKER_MARKER":
                    _rtn = Lang.txtMDChartGroupType_RollingCash + "-" + Lang.txtMarker;
                    break;
                case "AreaMacauProduct_AREAMACAUPRODUCT_ROLLING_A":
                    _rtn = Lang.txtMDChartGroupType_AreaMacauProduct + "-" + Lang.txtChipTypeA;
                    break;
                case "AreaMacauProduct_AREAMACAUPRODUCT_TEL":
                    _rtn = Lang.txtMDChartGroupType_AreaMacauProduct + "-" + Lang.global_txtCustTelB;
                    break;
                case "AreaMacauProduct_AREAMACAUPRODUCT_ROLLING_CNY":
                    _rtn = Lang.txtMDChartGroupType_AreaMacauProduct + "-" + Lang.txtCNY;
                    break;
                case "AreaMacauProduct_AREAMACAUPRODUCT_ROLLING_B":
                    _rtn = Lang.txtMDChartGroupType_AreaMacauProduct + "-" + Lang.txtBRolling;
                    break;
                case "AreaMacauProduct_AREAMACAUPRODUCT_ROLLING_OPERATE":
                    _rtn = Lang.txtMDChartGroupType_AreaMacauProduct + "-" + Lang.txtOperate;
                    break;
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_A":
                    _rtn = Lang.txtMDChartGroupType_AreaManilaProduct + "-" + Lang.txtChipTypeA;
                    break;
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_B":
                    _rtn = Lang.txtMDChartGroupType_AreaManilaProduct + "-" + Lang.txtBRolling;
                    break;
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_TELEBET":
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_TEL":
                    _rtn = Lang.txtMDChartGroupType_AreaManilaProduct + "-" + Lang.global_txtCustTelB;
                    break;
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_OPERATE":
                    _rtn = Lang.txtMDChartGroupType_AreaManilaProduct + "-" + Lang.txtOperate;
                    break;
                case "AreaManilaProduct_AREAMANILAPRODUCT_ROLLING_CNY":
                    _rtn = Lang.txtMDChartGroupType_AreaManilaProduct + "-" + Lang.txtCNY;
                    break;
                case "AreaOversea_AREAOVERSEA_AUST":
                    _rtn = Lang.txtMDFilter_AreaOversea_Aust;
                    break;
                case "AreaOversea_AREAOVERSEA_VIETNAM":
                    _rtn = Lang.txtMDFilter_AreaOversea_Vietnam;
                    break;
                case "AreaOversea_AREAOVERSEA_KOREA":
                    _rtn = Lang.txtMDFilter_AreaOversea_Korea;
                    break;
                case "AreaOverseaProduct_AREAOVERSEAPRODUCT_ROLLING_A":
                    _rtn = Lang.txtMDFilter_AreaOverseaProduct_Rolling_A;
                    break;
                case "AreaOverseaProduct_AREAOVERSEAPRODUCT_ROLLING_B":
                    _rtn = Lang.txtMDFilter_AreaOverseaProduct_Rolling_B;
                    break;
                case "AreaOverseaProduct_AREAOVERSEAPRODUCT_ROLLING_TEL":
                    _rtn = Lang.txtMDFilter_AreaOverseaProduct_Rolling_Tel;
                    break;
                case "AreaOverseaProduct_AREAOVERSEAPRODUCT_ROLLING_OPERATE":
                    _rtn = Lang.txtMDFilter_AreaOverseaProduct_Rolling_Op;
                    break;
                case "AreaOverseaProduct_AREAOVERSEAPRODUCT_ROLLING_CNY":
                    _rtn = Lang.txtMDFilter_AreaOverseaProduct_Rolling_CNY;
                    break;
                case "FOREIGNTOURCNT":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt;
                    break;
                case "FOREIGNTOURCNT_01":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtJanuary;
                    break;
                case "FOREIGNTOURCNT_02":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtFebruary;
                    break;
                case "FOREIGNTOURCNT_03":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtMarch;
                    break;
                case "FOREIGNTOURCNT_04":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtApril;
                    break;
                case "FOREIGNTOURCNT_05":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtMay;
                    break;
                case "FOREIGNTOURCNT_06":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtJune;
                    break;
                case "FOREIGNTOURCNT_07":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtJuly;
                    break;
                case "FOREIGNTOURCNT_08":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtAugust;
                    break;
                case "FOREIGNTOURCNT_09":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtSeptember;
                    break;
                case "FOREIGNTOURCNT_10":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtOctober;
                    break;
                case "FOREIGNTOURCNT_11":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtNovember;
                    break;
                case "FOREIGNTOURCNT_12":
                    _rtn = Lang.txtMDChartGroupType_ForeignTourCnt + "-" + Lang.txtDecember;
                    break;
                case "CurYearMthPlaceIn_CURYEARMTHPLACEIN_YESPLACEIN":
                    _rtn = Lang.txtMDFilter_CurYearMthPlaceIn_YesPlaceIn;
                    break;
                case "CurYearMthPlaceIn_CURYEARMTHPLACEIN_NOPLACEIN":
                    _rtn = Lang.txtMDFilter_CurYearMthPlaceIn_NoPlaceIn;
                    break;
                case "CreditPlaceIn_CREDITPLACEIN_YESPLACEIN":
                    _rtn = Lang.txtMDFilter_CreditPlaceIn_YesPlaceIn;
                    break;
                case "CreditPlaceIn_CREDITPLACEIN_NOPLACEIN":
                    _rtn = Lang.txtMDFilter_CreditPlaceIn_NoPlaceIn;
                    break;
                case "CashAndMarkerPlaceIn_CASHANDMARKERPLACEIN_MARKER":
                    _rtn = Lang.txtMDFilter_CashAndMarkerPlaceIn_Marker;
                    break;
                case "CashAndMarkerPlaceIn_CASHANDMARKERPLACEIN_CASH":
                    _rtn = Lang.txtMDFilter_CashAndMarkerPlaceIn_Cash;
                    break;
                case "TripType_TRIPTYPE_BOOKING":
                    _rtn = Lang.txtMDFilter_TripType_Booking;
                    break;
                case "TripType_TRIPTYPE_WALKIN":
                    _rtn = Lang.txtMDFilter_TripType_Walkin;
                    break;
                case "PlaceInGift_PLACEINGIFT_YESGIFT":
                    _rtn = Lang.txtMDFilter_PlaceInGift_YesGift;
                    break;
                case "PlaceInGift_PLACEINGIFT_NOGIFT":
                    _rtn = Lang.txtMDFilter_PlaceInGift_NoGift;
                    break;
                case "PlaceInRecord_PLACEINRECORD_MORESIXTYONE_LESSNINETY":
                    _rtn = Lang.txtMDFilter_PlaceInRecord_MoreSixtyOne_LessNinety;
                    break;
                case "PlaceInRecord_PLACEINRECORD_MORETHIRTYONE_LESSSIXTY":
                    _rtn = Lang.txtMDFilter_PlaceInRecord_MoreThirtyOne_LessSixty;
                    break;
                case "PlaceInRecord_PLACEINRECORD_FLOW":
                    _rtn = Lang.txtMDFilter_PlaceInRecord_Flow;
                    break;
                case "PlaceInRecord_PLACEINRECORD_CURMTH":
                    _rtn = Lang.txtMDFilter_PlaceInRecord_CurMth;
                    break;
                case "Credit_CREDIT_YESCREDIT_YESUSE":
                    _rtn = Lang.txtMDFilter_Credit_YesCredit_YesUse;
                    break;
                case "Credit_CREDIT_YESCREDIT_NOUSE":
                    _rtn = Lang.txtMDFilter_Credit_YesCredit_NoUse;
                    break;
                case "Credit_CREDIT_NOCREDIT":
                    _rtn = Lang.txtMDFilter_Credit_NoCredit;
                    break;
                case "Overdue_OVERDUE_YESOVERDUE":
                    _rtn = Lang.txtMDFilter_Overdue_YesOverdue;
                    break;
                case "Overdue_OVERDUE_NOOVERDUE":
                    _rtn = Lang.txtMDFilter_Overdue_NoOverdue;
                    break;
                case "DayPass_DAYPASS_NOOVERDUE":
                    _rtn = Lang.txtMDFilter_DayPass_NoOverdue;
                    break;
                case "DayPass_DAYPASS_MOREHUNDRED":
                    _rtn = Lang.txtMDFilter_DayPass_MoreHundred;
                    break;
                case "DayPass_DAYPASS_MOREONE_LESSTHIRTY":
                    _rtn = Lang.txtMDFilter_DayPass_MoreOne_LessThirty;
                    break;
                case "DayPass_DAYPASS_MORESIXTYONE_LESSHUNDRED":
                    _rtn = Lang.txtMDFilter_DayPass_MoreSixtyOne_LessHundred;
                    break;
                case "DayPass_DAYPASS_MORETHIRTYONE_LESSSIXTY":
                    _rtn = Lang.txtMDFilter_DayPass_MoreThirtyOne_LessSixty;
                    break;
                case "RollingRatio_ROLLINGRATIO_MOREZERO_LESSTHREE":
                    _rtn = Lang.txtMDFilter_RollingRatio_MoreZero_LessThree;
                    break;
                case "RollingRatio_ROLLINGRATIO_MORETEN":
                    _rtn = Lang.txtMDFilter_RollingRatio_MoreTen;
                    break;
                case "RollingRatio_ROLLINGRATIO_MORETHREE_LESSSIX":
                    _rtn = Lang.txtMDFilter_RollingRatio_MoreThree_LessSix;
                    break;
                case "RollingRatio_ROLLINGRATIO_MORESIX_LESSTEN":
                    _rtn = Lang.txtMDFilter_RollingRatio_MoreSix_LessTen;
                    break;
                case "NEWCREDITAGENTCNT01":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_1;
                    break;
                case "NEWCREDITAGENTCNT02":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_2;
                    break;
                case "NEWCREDITAGENTCNT03":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_3;
                    break;
                case "NEWCREDITAGENTCNT04":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_4;
                    break;
                case "NEWCREDITAGENTCNT05":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_5;
                    break;
                case "NEWCREDITAGENTCNT06":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_6;
                    break;
                case "NEWCREDITAGENTCNT07":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_7;
                    break;
                case "NEWCREDITAGENTCNT08":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_8;
                    break;
                case "NEWCREDITAGENTCNT09":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_9;
                    break;
                case "NEWCREDITAGENTCNT10":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_10;
                    break;
                case "NEWCREDITAGENTCNT11":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_11;
                    break;
                case "NEWCREDITAGENTCNT12":
                    _rtn = Lang.txtMDFilter_NewCreditAgentCnt_12;
                    break;
                case "ContactAgentCnt_CONTACTAGENTCNT_NOPLACEIN_NOCONTACT":
                    _rtn = Lang.txtMDChartGroupType_CurrMthAgentMeetUp_NoPlaceIn_NoContact;
                    break;
                case "ContactAgentCnt_CONTACTAGENTCNT_YESCONTACT":
                    _rtn = Lang.txtMDChartGroupType_CurrMthAgentMeetUp_YesContact;
                    break;
                case "ContactAgentCnt_CONTACTAGENTCNT_OVERDUETHIRTY_NOCONTACT":
                    _rtn = Lang.txtMDChartGroupType_CurrMthAgentMeetUp_OverdueThirty_NoContact;
                    break;
                case "ContactAgentCnt_CONTACTAGENTCNT_YESPLACEIN_NOCONTACT":
                    _rtn = Lang.txtMDChartGroupType_CurrMthAgentMeetUp_YesPlaceIn_NoContact;
                    break;
                case "ContactTypeCnt_Advice":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_Advice;
                    break;
                case "ContactTypeCnt_Complaint":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_Complaint;
                    break;
                case "ContactTypeCnt_Participant":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_Participant;
                    break;
                case "ContactTypeCnt_DinnerParty":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_DinnerParty;
                    break;
                case "ContactTypeCnt_Overdue_Marker":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_Overdue_Marker;
                    break;
                case "ContactTypeCnt_BreakRecord":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeAgentCnt_ContactTypeCnt_BreakRecord;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_DINNER":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_DINNER;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_DIGITAL":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_DIGITAL;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_ENTERTAIN":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_ENTERTAIN;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_ENTRY":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_ENTRY;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_MEETING":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_MEETING;
                    break;
                case "ContactTypeAgentCnt_CONTACTTYPEAGENTCNT_PHONE":
                    _rtn = Lang.txtMDChartGroupType_ContactTypeCnt_PHONE;
                    break;
                case "AGENTCOMPLAINTCNT_01":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtJanuary;
                    break;
                case "AGENTCOMPLAINTCNT_02":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtFebruary;
                    break;
                case "AGENTCOMPLAINTCNT_03":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtMarch;
                    break;
                case "AGENTCOMPLAINTCNT_04":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtApril;
                    break;
                case "AGENTCOMPLAINTCNT_05":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtMay;
                    break;
                case "AGENTCOMPLAINTCNT_06":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtJune;
                    break;
                case "AGENTCOMPLAINTCNT_07":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtJuly;
                    break;
                case "AGENTCOMPLAINTCNT_08":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtAugust;
                    break;
                case "AGENTCOMPLAINTCNT_09":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtSeptember;
                    break;
                case "AGENTCOMPLAINTCNT_10":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtOctober;
                    break;
                case "AGENTCOMPLAINTCNT_11":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtNovember;
                    break;
                case "AGENTCOMPLAINTCNT_12":
                    _rtn = Lang.txtMDChartGroupType_AgentComplaintCnt + "-" + Lang.txtDecember;
                    break;
                case "DatingRolling12Mths":
                    _rtn = Lang.txtDatingRolling12Mths;
                    break;
                case "DatingCurMthNewCreditNComms":
                    _rtn = Lang.txtDatingCurMthNewCreditNComms;
                    break;
                case "DatingCredit60DaysNoRolling":
                    _rtn = Lang.txtDatingCredit60DaysNoRolling;
                    break;
                case "DatingCredit3MthsLt5":
                    _rtn = Lang.txtDatingCredit3MthsLt5;
                    break;
                case "DatingCredit500M":
                    _rtn = Lang.txtDatingCredit500M;
                    break;
                case "DatingNewCredit3MthsLt5":
                    _rtn = Lang.txtNewCredit3MthsLt5;
                    break;
                case "DatingFallRolling3Mths":
                    _rtn = Lang.txtFallRolling3Mths;
                    break;
                case "DinnerRolling100M":
                    _rtn = Lang.txtRolling100M;
                    break;
                case "DinnerCreditOver20M":
                    _rtn = Lang.txtCreditOver20M;
                    break;
                case "DinnerRiseRolling200M":
                    _rtn = Lang.txtRiseRolling200M;
                    break;
                case "DinnerRiseWinLoss10M":
                    _rtn = Lang.txtRiseWinLoss10M;
                    break;
                case "DinnerCurMthWinLossNRollingRank":
                    _rtn = Lang.txtCurMthWinLossNRollingRank;
                    break;
                case "DatingRolling12Mths_Y":
                    _rtn = Lang.txtDatingRolling12Mths_Y;
                    break;
                case "DatingCurMthNewCreditNComms_Y":
                    _rtn = Lang.txtDatingCurMthNewCreditNComms_Y;
                    break;
                case "DatingCredit60DaysNoRolling_Y":
                    _rtn = Lang.txtDatingCredit60DaysNoRolling_Y;
                    break;
                case "DatingCredit3MthsLt5_Y":
                    _rtn = Lang.txtDatingCredit3MthsLt5_Y;
                    break;
                case "DatingCredit500M_Y":
                    _rtn = Lang.txtDatingCredit500M_Y;
                    break;
                case "DatingNewCredit3MthsLt5_Y":
                    _rtn = Lang.txtNewCredit3MthsLt5_Y;
                    break;
                case "DatingFallRolling3Mths_Y":
                    _rtn = Lang.txtFallRolling3Mths_Y;
                    break;
                case "DatingRolling12Mths_N":
                    _rtn = Lang.txtDatingRolling12Mths_N;
                    break;
                case "DatingCurMthNewCreditNComms_N":
                    _rtn = Lang.txtDatingCurMthNewCreditNComms_N;
                    break;
                case "DatingCredit60DaysNoRolling_N":
                    _rtn = Lang.txtDatingCredit60DaysNoRolling_N;
                    break;
                case "DatingCredit3MthsLt5_N":
                    _rtn = Lang.txtDatingCredit3MthsLt5_N;
                    break;
                case "DatingCredit500M_N":
                    _rtn = Lang.txtDatingCredit500M_N;
                    break;
                case "DatingNewCredit3MthsLt5_N":
                    _rtn = Lang.txtNewCredit3MthsLt5_N;
                    break;
                case "DatingFallRolling3Mths_N":
                    _rtn = Lang.txtFallRolling3Mths_N;
                    break;
                case "DinnerRolling100M_Y":
                    _rtn = Lang.txtRolling100M_Y;
                    break;
                case "DinnerCreditOver20M_Y":
                    _rtn = Lang.txtCreditOver20M_Y;
                    break;
                case "DinnerRiseRolling200M_Y":
                    _rtn = Lang.txtRiseRolling200M_Y;
                    break;
                case "DinnerRiseWinLoss10M_Y":
                    _rtn = Lang.txtRiseWinLoss10M_Y;
                    break;
                case "DinnerCurMthWinLossNRollingRank_Y":
                    _rtn = Lang.txtCurMthWinLossNRollingRank_Y;
                    break;
                case "DinnerRolling100M_N":
                    _rtn = Lang.txtRolling100M_N;
                    break;
                case "DinnerCreditOver20M_N":
                    _rtn = Lang.txtCreditOver20M_N;
                    break;
                case "DinnerRiseRolling200M_N":
                    _rtn = Lang.txtRiseRolling200M_N;
                    break;
                case "DinnerRiseWinLoss10M_N":
                    _rtn = Lang.txtRiseWinLoss10M_N;
                    break;
                case "DinnerCurMthWinLossNRollingRank_N":
                    _rtn = Lang.txtCurMthWinLossNRollingRank_N;
                    break;
                case "NewCreditAgentUsage_NEWCREDITAGENT_NOTUSED":
                    _rtn = Lang.txtNewCreditAgentUsage_NotUsed;
                    break;
                case "NewCreditAgentUsage_NEWCREDITAGENT_USED":
                    _rtn = Lang.txtNewCreditAgentUsage_Used;
                    break;
                case "EXCELPERFCONTACT":
                    _rtn = Lang.txtDinner + Lang.txtDate + Lang.txtSituation;
                    break;
                case "NOTSTANDARDCONTACT":
                    _rtn = Lang.txtNotStandardContact + Lang.txtSituation;
                    break;
                case "EXCELPERFCONTACT_DINNER":
                    _rtn = Lang.txtDiningType;
                    break;
                case "EXCELPERFCONTACT_MEETING":
                    _rtn = Lang.txtMeetingType;
                    break;
                case "NOTSTANDARDCONTACT_MEETING":
                    _rtn = Lang.txtMeetingType;
                    break;
                case "NOTSTANDARDCONTACT_ENTERTAIN":
                    _rtn = Lang.txtEntertainType;
                    break;
                case "APPOINTDINNERFINISHED":
                    _rtn = Lang.txtAppointDinnerOverview + " - " + Lang.Action_Complete;
                    break;
                case "APPOINTDINNERUNFINISHED":
                    _rtn = Lang.txtAppointDinnerOverview + " - " + Lang.txtInComplete;
                    break;

                default:
                    _rtn = Lang.txtAgentLst;
                    //_rtn = wGroupTypeCode;
                    break;

            }

            return _rtn;
        }

        private void LoadAchieveChart() {
            VisFirstPage = true;
            VisAchieve = Visibility.Visible;

            FirstPageName = FirstPageTitle + Lang.txtAchievements;
            UcMDChartAchieveVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartAchieveVM.LoadData();
            IsMeetingOrDinner = true;
            UCMDAgentListVM.Title = Lang.txtAgentLst;
        }

        private void LoadMarkerChart() {
            VisFirstPage = true;
            VisMarker = Visibility.Visible;

            FirstPageLocation = MDChartGroupType.TotalRollingMarker;
            FirstPageName = FirstPageTitle + Lang.CashTypeIOU;
            UcMDChartMarkerVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartMarkerVM.LoadData();
            IsMeetingOrDinner = true;
            UCMDAgentListVM.Title = Lang.txtAgentLst;
        }

        private async Task LoadDating() {

            long _TeamId = 0;
            string _agentList;
            VisDating = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.typeTASK_MEETING_Core;
            FirstPageLocation = MDChartGroupType.Dating;

            if (UcMDTeamListVM.SelectedDataSetTeam != null) _TeamId = UcMDTeamListVM.SelectedDataSetTeam.wTeamRID ?? 0;

            UcMDChartDatingVM = new UcMDChartDatingViewModel();


            try {
                UcMDChartDatingVM.IsBusy = true;
                await LoadinitDating();

                UcMDChartDatingVM.LoadDating(this.MeetingList);

                if (UcMDChartDatingVM.DatingDataLst != null && UcMDChartDatingVM.DatingDataLst.Count > 0) {
                    _agentList = UcMDChartDatingVM.DatingDataLst.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListForMeetingAndDinner = _agentList;
                    UCMDAgentListVM.AgentListStr = _agentList;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartDatingVM.IsBusy = false;
            }
        }

        void LoadContactChart() {

            VisFirstPage = true;
            VisContact = Visibility.Visible;
            FirstPageLocation = MDChartGroupType.ContactAgentCnt;

            FirstPageName = FirstPageTitle + Lang.txtContect;
            UcMDChartContactVM.SetRequest(UsrRID, (UcMDChartTopInfoVM != null && UcMDChartTopInfoVM.UcDateVM != null) ? UcMDChartTopInfoVM.UcDateVM.wYearMth : "", LoginInfo.wLineGrp, Role, TeamRID);
            UcMDChartContactVM.LoadData();
            IsMeetingOrDinner = true;

            UCMDAgentListVM.Title = Lang.txtAgentLst;
        }

        void LoadTrip() {
            VisChart = false;
            VisFirstPage = true;

            FirstPageName = FirstPageTitle + Lang.txtMDAgentTripList;
            UCMDAgentTripListVM.SearchPanelVM.ClearControl();
            UCMDAgentTripListVM.SearchPanelVM.AddControl("wGroupType", MDChartGroupType.TripType.ToString());
            UCMDAgentTripListVM.VisTitle = Visibility.Collapsed;
            UCMDAgentTripListVM.VisSearchPanel = Visibility.Visible;
            UCMDAgentTripListVM.YearMth = UcMDChartTopInfoVM.UcDateVM.wYearMth;
            UCMDAgentTripListVM.Role = Role;
            UCMDAgentTripListVM.TeamRID = TeamRID;
            UCMDAgentTripListVM.SearchLstCommand.Execute(null);
        }

        private async Task LoadDining() {

            string _agentList;
            VisDining = true;
            VisFirstPage = true;
            FirstPageName = FirstPageTitle + Lang.txtDinner;
            FirstPageLocation = MDChartGroupType.Dinner;



            UcMDChartDiningVM = new UcMDChartDiningViewModel();



            try {
                UcMDChartDiningVM.IsBusy = true;
                await LoadInitDining();

                UcMDChartDiningVM.LoadDining(this.DinnerList);

                if (UcMDChartDiningVM.ResultList != null && UcMDChartDiningVM.ResultList.Count > 0) {
                    _agentList = UcMDChartDiningVM.ResultList.Select(s => s.wGroupAgentList).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                    _agentList = string.Join(",", _agentList.Split(',').Distinct()).Trim(',');

                    UCMDAgentListVM.AgentListForMeetingAndDinner = _agentList;
                    UCMDAgentListVM.AgentListStr = _agentList;
                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                UcMDChartDiningVM.IsBusy = false;
            }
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
            VisTeamMemberCompare = false;
            VisExcelPerfContact = false;
            VisNotStandardContact = false;
            VisReturnMCommSet = false;
            VisAppointDinner = false;

            //Visibility of chart ending

            //Visibility of chart/trip tracking beginning
            VisChart = true;

            //Visibility of chart/trip tracking ending

            //Visibility of others or other setting
            VisAgent = false;
            VisFirstPage = false;
            VisSecondPage = false;
            VisThirdPage = false;
            FirstPageName = string.Empty;
            SecondPageName = string.Empty;

            IsMeetingOrDinner = IsMember;

            IsShowMemberDtl = false;

            UCMDAgentListVM.Title = Lang.txtMDAgentList;
            UcMDTeamListVM.Title = Lang.txtTeamList;
            UcMDTeamMemberListVM.Title = Lang.txtTeamMemberLst;
        }

        private async void OnShowPageCommand(object pParam, EventArgs e) {
            ResetUI();
            if (pParam.ToString() != "MAINCHART" && pParam.ToString() != "FIRSTPAGE" && pParam.ToString() != "SECONDPAGE")
                CleanupChart();
            //Clear Agent List Filter
            UCMDAgentListVM.AgentListForMeetingAndDinner = string.Empty;
            UCMDAgentListVM.AgentListStr = string.Empty;
            switch (pParam.ToString()) {
                case "MAINCHART":
                    UsrRID = OriginalUsrRID;
                    TeamRID = OriginalTeamRID;
                    Role = OriginalRole;
                    FirstPageTitle = "(" + LoginInfo.wCName + ")";
                    IsMember = Role == "MEMBER";

                    LoadData();
                    IsSetOriginalInfo = true;
                    ShowCRMRightBar = false;
                    IsMeetingOrDinner = IsMember;

                    break;
                case "FIRSTPAGE":
                    switch (FirstPageLocation) {
                        case MDChartGroupType.AccountMainStructureV2_Summary:
                            VisAccountStructure = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtAccountStructure;
                            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                            UcMDChartAccountStructureVM.VisActive = false;
                            UcMDChartAccountStructureVM.VisInactive = false;
                            break;
                        case MDChartGroupType.AgentChange:
                            VisAgent = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtAgentChange;
                            FirstPageLocation = MDChartGroupType.AgentChange;
                            break;
                        case MDChartGroupType.LocationSummary:
                            VisLocation = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtLocation;
                            FirstPageLocation = MDChartGroupType.LocationSummary;
                            break;
                        case MDChartGroupType.CurYearMthPlaceIn:
                            VisPlaceIn = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtPlaceIn;
                            FirstPageLocation = MDChartGroupType.CurYearMthPlaceIn;
                            break;
                        case MDChartGroupType.NoOfDays:
                            VisNoOfDays = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtGame;
                            FirstPageLocation = MDChartGroupType.NoOfDays;
                            break;
                        case MDChartGroupType.WorkingStatus:
                            VisRatio = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtWorkingStatus;
                            FirstPageLocation = MDChartGroupType.WorkingStatus;
                            break;
                        case MDChartGroupType.New_Credit:
                            VisCredit = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtNewCredit;
                            FirstPageLocation = MDChartGroupType.New_Credit;
                            break;
                        case MDChartGroupType.Product:
                            VisCredit = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtProduct;
                            FirstPageLocation = MDChartGroupType.Product;
                            break;
                        case MDChartGroupType.Appointment:
                            VisAppointment = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtAppointmentStatus;
                            FirstPageLocation = MDChartGroupType.Appointment;
                            break;
                        case MDChartGroupType.TeamStructure:
                            VisTeamStructure = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
                            FirstPageLocation = MDChartGroupType.TeamStructure;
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
                            FirstPageName = FirstPageTitle + Lang.txtAccountStructure;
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
                            FirstPageName = FirstPageTitle + Lang.txtAccountStructure;
                            SecondPageName = Lang.typeStatus_I;
                            FirstPageLocation = MDChartGroupType.AccountMainStructureV2_Summary;
                            SecondPageLocation = MDChartGroupType.AccountMainStructureV2_Inactive;
                            UcMDChartAccountStructureVM.VisActive = false;
                            UcMDChartAccountStructureVM.VisInactive = true;
                            break;
                        case MDChartGroupType.MemberSpread:
                            VisMemberSpread = true;
                            VisFirstPage = true;
                            FirstPageName = FirstPageTitle + Lang.txtTeamStructure;
                            FirstPageLocation = MDChartGroupType.TeamStructure;
                            VisSecondPage = true;
                            SecondPageName = FirstPageTitle + Lang.txtMemberSpread;
                            SecondPageLocation = MDChartGroupType.MemberSpread;
                            break;
                    }
                    break;

                case "ACCOUNTSTRUCTURE":
                    LoadAccountStructure();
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
                    await LoadDating();
                    LoadAgentList();
                    break;
                case "DINING":
                    IsMeetingOrDinner = true;
                    await LoadDining();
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
                    if (UcMDTeamListVM.DataSet_TeamLst_FULL != null && UcMDTeamListVM.DataSet_TeamLst_FULL.Where(x => x.wIsChecked == true).Any())
                        LoadTeamCompare(UcMDTeamListVM.DataSet_TeamLst_FULL.Where(x => x.wIsChecked == true).ToList());
                    else {
                        ShowMessage(DialogType.Warning, Lang.txtMsgChooseTeamOnList);
                    }
                    break;
                case "TeamMemberCompare":
                    IsShowMemberDtl = true;
                    if (UcMDTeamMemberListVM.DataSet_TeamMemberLst_FULL != null && UcMDTeamMemberListVM.DataSet_TeamMemberLst_FULL.Where(x => x.wIsChecked == true).Any()) {

                        LoadTeamMemberCompare();
                    } else {
                        VisTeamMemberCompare = true;
                        ShowMessage(DialogType.Warning, Lang.txtMsgChooseTeamOnList);

                    }

                    break;
                case "MemeberSpread":
                    LoadMemeberSpread();
                    IsShowMemberDtl = true;
                    LoadTeamMemberListUC();
                    break;

                case "EXCELPERFCONTACT":
                    LoadExcelPerfContact();
                    LoadAgentList();
                    break;
                case "NOTSTANDARDCONTACT":
                    LoadNotStandardContact();
                    LoadAgentList();
                    break;
                case "RETURNMCOMM":
                    LoadReturnMCommission();
                    IsMeetingOrDinner = true;
                    IsShowMemberDtl = false;
                    LoadAgentList();
                    break;
                case "APPOINTDINNER":
                    LoadAppointDinner();
                    IsMeetingOrDinner = true;
                    IsShowMemberDtl = false;
                    LoadAgentList();
                    break;
            }

            if (pParam.ToString() != "MAINCHART" && pParam.ToString() != "FIRSTPAGE" && pParam.ToString() != "SECONDPAGE" && !pParam.ToString().ToUpper().StartsWith("LOCATION")
            && pParam.ToString() != "PRODUCT" && pParam.ToString() != "TotalRollingOperate" && pParam.ToString() != "TotalRollingCNY" && pParam.ToString() != "TotalRollingTel") {
                if (IsMeetingOrDinner) {
                    LoadAgentList();
                }
                RaisePropertyChanged("IsMeetingOrDinner");
            }
        }

        void OnTeamListSelected(object pParam, EventArgs e) {
            GetMDTeamList_MDD_V2Result obj = pParam as GetMDTeamList_MDD_V2Result;
            MDChartGroupType currUC;
            if (VisSecondPage)
                currUC = SecondPageLocation;
            else if (VisThirdPage)
                currUC = ThirdPageLocation;
            else
                currUC = FirstPageLocation;
            switch (currUC) {
                case MDChartGroupType.IOURtnRatio:
                    LoadIOURtnRatio(obj.wTeamRID ?? 0);
                    break;
            }
        }

        //void OnShowCompareCommand(object sender, EventArgs e) {
        //IsShowMemberDtl = true;
        //LoadTeamMemberListUC();
        //}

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

            if (_UcMDChartReturnMCommSetVM != null) {
                _UcMDChartReturnMCommSetVM.Cleanup();
            }

            if (UcMDChartAppointDinnerVM != null) {
                UcMDChartAppointDinnerVM.Cleanup();
            }

        }

        private void SetOriginalInfo() {
            OriginalRole = Role;
            OriginalTeamRID = TeamRID;
            OriginalUsrRID = UsrRID;
        }

        private void OnKPI_Command(object param, object p) {
            string _name = string.Empty;
            if (param != null) {
                //Save the latest info before clicking KPI Change because Role and Team will be changed according to YearMth 
                //Only re-set until re-click the KPI header
                if (IsSetOriginalInfo) {
                    SetOriginalInfo();
                    IsSetOriginalInfo = false;
                }

                var _values = (object[])param;
                UsrRID = (long)_values[0];
                TeamRID = (long)_values[1];
                Role = (string)_values[2];
                _name = (string)_values[3];


                IsMember = Role == "MEMBER";
                FirstPageTitle = "(" + LoginInfo.wCName + " - " + _name + ")";

                LoadData();
                ShowCRMRightBar = false;
                IsMeetingOrDinner = IsMember = UcMDChartTopInfoVM.IsMember;
            }
        }


        #endregion "private function"
    }
}
