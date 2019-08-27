using DevExpress.Mvvm;
using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Windows;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (__UcTopDateVM != null) {
                __UcTopDateVM.PropertyChanged -= __UcTopDateVM_PropertyChanged;
            }
            if (__UcAgentLabelVM != null) {
                __UcAgentLabelVM.Cleanup();
            }
            if (__CRMDashboardAgentAchieveViewModel != null) {
                __CRMDashboardAgentAchieveViewModel.Cleanup();
            }
            if (__CRMDashboardAgentCheckInViewModel != null) {
                __CRMDashboardAgentCheckInViewModel.Cleanup();
            }
            if (__CRMDashboardAgentCommentViewModel != null) {
                __CRMDashboardAgentCommentViewModel.Cleanup();
            }
            if (__CRMDashboardAgentCreditViewModel != null) {
                __CRMDashboardAgentCreditViewModel.Cleanup();
            }
            if (__CRMDashboardAgentExpenseViewModel != null) {
                __CRMDashboardAgentExpenseViewModel.Cleanup();
            }
            if (__CRMDashboardAgentGamblingViewModel != null) {
                __CRMDashboardAgentGamblingViewModel.Cleanup();
            }
            if (__CRMDashboardAgentHabitViewModel != null) {
                __CRMDashboardAgentHabitViewModel.Cleanup();
            }
            if (__CRMDashboardAgentIdentityViewModel != null) {
                //__CRMDashboardAgentIdentityViewModel.PropertyChanged -= __CRMDashboardAgentIdentityViewModel_PropertyChanged;
                __CRMDashboardAgentIdentityViewModel.Cleanup();
            }
            if (__CRMDashboardAgentIOUViewModel != null) {
                __CRMDashboardAgentIOUViewModel.Cleanup();
            }
            if (__CRMDashboardAgentMeetUpViewModel != null) {
                __CRMDashboardAgentMeetUpViewModel.Cleanup();
            }
            if (__CRMDashboardAgentCalendarViewModel != null) {
                __CRMDashboardAgentCalendarViewModel.Cleanup();
            }
            if (__CRMDashboardAgentCustomerViewModel != null) {
                __CRMDashboardAgentCustomerViewModel.Cleanup();
            }
            if (__CRMDashboardAgentDocumentViewModel != null) {
                __CRMDashboardAgentDocumentViewModel.Cleanup();
            }

            if (__CRMDashboardBookingViewModel != null) {
                __CRMDashboardBookingViewModel.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardViewModel>(TypeKey);
        }

        #region private properties

        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;
        private int __curAgentPhotoIndex = 0;
        #endregion

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCRMDASHBOARD;
            base.TitleName = Lang.global_txtAgentCRMDashboard;

            base.Set_ViewModel();
        }

        public CRMDashboardViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            AuthCommand = new RelayCommand(OnAuthCommand);
            ShowAdvButtonCommand = new RelayCommand(() => ShowAgentSummaryAuthButton_ADV = !ShowAgentSummaryAuthButton_ADV);
            EditAgentCommand = new RelayCommand(OnEditAgentCommand);
            EditAgentExtCommand = new RelayCommand(OnEditAgentExtCommand);
            EditAgentExtMembershipCommand = new RelayCommand(OnEditAgentExtMembershipCommand);
            EditAgentIDCommand = new RelayCommand(OnEditAgentIDCommand);
            NewUnderAgentCommand = new RelayCommand(OnNewUnderAgentCommand);
            NewAuthorizeCommand = new RelayCommand(OnNewAuthorizeCommand);
            Call_FinancialCentreCommand = new RelayCommand(Call_FinancialCentre);
            Call_GroupMarkerInfoCommand = new RelayCommand(Call_GroupMarkerInfo);
            AddNewIOUCommand = new RelayCommand(OnAddNewIOUCommand);
            SettleTranCommand = new RelayCommand(OnSettleTranCommand);
            SettleTran_V3Command = new RelayCommand(OnSettleTran_V3Command);
            StoreCTransferToCommand = new RelayCommand(OnStoreCTransferToCommand);
            CreateLIMOBookingCommand = new RelayCommand(OnCreateLIMOBookingCommand);
            AddNewExpCommand = new RelayCommand(OnAddNewExpCommand);
            EditCreditCommand = new RelayCommand(OnEditCreditCommand);
            LatestSalaryCommand = new RelayCommand(OnLatestSalaryCommand);
            New2ndShareHolderGroupCommand = new RelayCommand(OnNew2ndShareHolderGroupCommand);
            ChipTranConvertCommand = new RelayCommand(OnChipTranConvertCommand);
            ChipTranCurrExchangeCommand = new RelayCommand(OnChipTranCurrExchangeCommand);
            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
            TopBarClickCommand = new RelayCommand(OnTopBarClickCommand);
            RightURLBarClickCommand = new RelayCommand(OnRightURLBarClickCommand);
            TopURLBarClickCommand = new RelayCommand(OnTopBarURLClickCommand);
            SwitchPageCommand = new RelayCommand(OnSwitchPageCommand);
            Check_HeaderVis();

        }

        #region commands
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        public RelayCommand AuthCommand { get; private set; }
        public RelayCommand ShowAdvButtonCommand { get; private set; }
        public RelayCommand EditAgentCommand { get; private set; }
        public RelayCommand EditAgentExtCommand { get; private set; }
        public RelayCommand EditAgentExtMembershipCommand { get; private set; }

        public RelayCommand EditAgentIDCommand { get; private set; }
        public RelayCommand NewUnderAgentCommand { get; private set; }
        public RelayCommand NewAuthorizeCommand { get; private set; }
        public RelayCommand Call_FinancialCentreCommand { get; private set; }
        public RelayCommand Call_GroupMarkerInfoCommand { get; private set; }
        public RelayCommand AddNewIOUCommand { get; private set; }
        public RelayCommand SettleTranCommand { get; private set; }
        public RelayCommand SettleTran_V3Command { get; private set; }
        public RelayCommand StoreCTransferToCommand { get; private set; }
        public RelayCommand CreateLIMOBookingCommand { get; private set; }
        public RelayCommand AddNewExpCommand { get; private set; }
        public RelayCommand EditCreditCommand { get; private set; }
        public RelayCommand LatestSalaryCommand { get; private set; }
        public RelayCommand New2ndShareHolderGroupCommand { get; private set; }
        public RelayCommand ChipTranConvertCommand { get; private set; }
        public RelayCommand ChipTranCurrExchangeCommand { get; private set; }
        public RelayCommand RightBarClickCommand { get; private set; }
        public RelayCommand TopBarClickCommand { get; private set; }
        public RelayCommand RightURLBarClickCommand { get; private set; }
        public RelayCommand TopURLBarClickCommand { get; private set; }
        public RelayCommand SwitchPageCommand { get; private set; }



        #endregion

        #region getters and setters

        private string __AgentCode;
        public string AgentCode { get { return __AgentCode; } set { Set(() => AgentCode, ref __AgentCode, value); } }

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); ReloadAgentSummaryHtml(); } }

        private int __headerHeight = 40;

        public int HeaderHeight {
            get { return __headerHeight; }
            set { __headerHeight = value; }
        }

        private bool __showAgentSummaryAuthButton_ADV = false;

        public bool ShowAgentSummaryAuthButton_ADV {
            get { return __showAgentSummaryAuthButton_ADV; }
            set {
                Set(() => HeaderHeight, ref __headerHeight, value ? 70 : 40);
                Set(() => ShowAgentSummaryAuthButton_ADV, ref __showAgentSummaryAuthButton_ADV, value);
            }
        }

        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();
        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }


        private bool __IsShowAgentInfo = false;
        public bool IsShowAgentInfo { get { return __IsShowAgentInfo; } set { Set(() => IsShowAgentInfo, ref __IsShowAgentInfo, value); } }

        private bool __IsShowAgentInfoDtl = false;
        public bool IsShowAgentInfoDtl { get { return __IsShowAgentInfoDtl; } set { Set(() => IsShowAgentInfoDtl, ref __IsShowAgentInfoDtl, value); } }

        private bool __IsShowAgentAchieve = false;
        public bool IsShowAgentAchieve { get { return __IsShowAgentAchieve; } set { Set(() => IsShowAgentAchieve, ref __IsShowAgentAchieve, value); } }

        private bool __IsShowAgentAchieveDtl = false;
        public bool IsShowAgentAchieveDtl { get { return __IsShowAgentAchieveDtl; } set { Set(() => IsShowAgentAchieveDtl, ref __IsShowAgentAchieveDtl, value); } }

        private bool __IsShowAgentCheckIn = false;
        public bool IsShowAgentCheckIn { get { return __IsShowAgentCheckIn; } set { Set(() => IsShowAgentCheckIn, ref __IsShowAgentCheckIn, value); } }

        private bool __IsShowAgentCheckInDtl = false;
        public bool IsShowAgentCheckInDtl { get { return __IsShowAgentCheckInDtl; } set { Set(() => IsShowAgentCheckInDtl, ref __IsShowAgentCheckInDtl, value); } }

        private bool __IsShowAgentIOU = false;
        public bool IsShowAgentIOU { get { return __IsShowAgentIOU; } set { Set(() => IsShowAgentIOU, ref __IsShowAgentIOU, value); } }

        private bool __IsShowAgentIOUDtl = false;
        public bool IsShowAgentIOUDtl { get { return __IsShowAgentIOUDtl; } set { Set(() => IsShowAgentIOUDtl, ref __IsShowAgentIOUDtl, value); } }

        private bool __IsShowAgentCredit = false;
        public bool IsShowAgentCredit { get { return __IsShowAgentCredit; } set { Set(() => IsShowAgentCredit, ref __IsShowAgentCredit, value); } }

        private bool __IsShowAgentCreditDtl = false;
        public bool IsShowAgentCreditDtl { get { return __IsShowAgentCreditDtl; } set { Set(() => IsShowAgentCreditDtl, ref __IsShowAgentCreditDtl, value); } }

        private bool __IsShowAgentGambling = false;
        public bool IsShowAgentGambling { get { return __IsShowAgentGambling; } set { Set(() => IsShowAgentGambling, ref __IsShowAgentGambling, value); } }

        private bool __IsShowAgentGamblingDtl = false;
        public bool IsShowAgentGamblingDtl { get { return __IsShowAgentGamblingDtl; } set { Set(() => IsShowAgentGamblingDtl, ref __IsShowAgentGamblingDtl, value); } }

        private bool __IsShowAgentExpense = false;
        public bool IsShowAgentExpense { get { return __IsShowAgentExpense; } set { Set(() => IsShowAgentExpense, ref __IsShowAgentExpense, value); } }

        private bool __IsShowAgentExpenseDtl = false;
        public bool IsShowAgentExpenseDtl { get { return __IsShowAgentExpenseDtl; } set { Set(() => IsShowAgentExpenseDtl, ref __IsShowAgentExpenseDtl, value); } }

        private bool __IsShowAgentMeetUp = false;
        public bool IsShowAgentMeetUp { get { return __IsShowAgentMeetUp; } set { Set(() => IsShowAgentMeetUp, ref __IsShowAgentMeetUp, value); } }

        private bool __IsShowAgentMeetUpDtl = false;
        public bool IsShowAgentMeetUpDtl { get { return __IsShowAgentMeetUpDtl; } set { Set(() => IsShowAgentMeetUpDtl, ref __IsShowAgentMeetUpDtl, value); } }

        private bool __IsShowAgentComment = false;
        public bool IsShowAgentComment { get { return __IsShowAgentComment; } set { Set(() => IsShowAgentComment, ref __IsShowAgentComment, value); } }

        private bool __IsShowAgentCommentDtl = false;
        public bool IsShowAgentCommentDtl { get { return __IsShowAgentCommentDtl; } set { Set(() => IsShowAgentCommentDtl, ref __IsShowAgentCommentDtl, value); } }

        private bool __IsShowAgentHabit = false;
        public bool IsShowAgentHabit { get { return __IsShowAgentHabit; } set { Set(() => IsShowAgentHabit, ref __IsShowAgentHabit, value); } }

        private bool __IsShowAgentHabitDtl = false;
        public bool IsShowAgentHabitDtl { get { return __IsShowAgentHabitDtl; } set { Set(() => IsShowAgentHabitDtl, ref __IsShowAgentHabitDtl, value); } }

        private bool __IsShowAgentCustomer = false;
        public bool IsShowAgentCustomer { get { return __IsShowAgentCustomer; } set { Set(() => IsShowAgentCustomer, ref __IsShowAgentCustomer, value); } }

        private bool __IsShowAgentCustomerDtl = false;
        public bool IsShowAgentCustomerDtl { get { return __IsShowAgentCustomerDtl; } set { Set(() => IsShowAgentCustomerDtl, ref __IsShowAgentCustomerDtl, value); } }

        private bool __IsShowAgentDocument = false;
        public bool IsShowAgentDocument { get { return __IsShowAgentDocument; } set { Set(() => IsShowAgentDocument, ref __IsShowAgentDocument, value); } }

        private bool __IsShowAgentDocumentDtl = false;
        public bool IsShowAgentDocumentDtl { get { return __IsShowAgentDocumentDtl; } set { Set(() => IsShowAgentDocumentDtl, ref __IsShowAgentDocumentDtl, value); } }

        private bool __IsAgentInfoBusy = false;
        public bool IsAgentInfoBusy { get { return __IsAgentInfoBusy; } set { Set(() => IsAgentInfoBusy, ref __IsAgentInfoBusy, value); } }

        private bool __IsAgenAchieveBusy = false;
        public bool IsAgenAchieveBusy { get { return __IsAgenAchieveBusy; } set { Set(() => IsAgenAchieveBusy, ref __IsAgenAchieveBusy, value); } }

        private bool __IsAgentCheckInBusy = false;
        public bool IsAgentCheckInBusy { get { return __IsAgentCheckInBusy; } set { Set(() => IsAgentCheckInBusy, ref __IsAgentCheckInBusy, value); } }

        private bool __IsAgentIOUBusy = false;
        public bool IsAgentIOUBusy { get { return __IsAgentIOUBusy; } set { Set(() => IsAgentIOUBusy, ref __IsAgentIOUBusy, value); } }

        private bool __IsAgentCreditBusy = false;
        public bool IsAgentCreditBusy { get { return __IsAgentCreditBusy; } set { Set(() => IsAgentCreditBusy, ref __IsAgentCreditBusy, value); } }

        private bool __IsAgentGambling = false;
        public bool IsAgentGambling { get { return __IsAgentGambling; } set { Set(() => IsAgentGambling, ref __IsAgentGambling, value); } }

        private bool __IsAgentExpenseBusy = false;
        public bool IsAgentExpenseBusy { get { return __IsAgentExpenseBusy; } set { Set(() => IsAgentExpenseBusy, ref __IsAgentExpenseBusy, value); } }

        private bool __IsAgentMeetUpBusy = false;
        public bool IsAgentMeetUpBusy { get { return __IsAgentMeetUpBusy; } set { Set(() => IsAgentMeetUpBusy, ref __IsAgentMeetUpBusy, value); } }

        private bool __IsAgentCommentBusy = false;
        public bool IsAgentCommentBusy { get { return __IsAgentCommentBusy; } set { Set(() => IsAgentCommentBusy, ref __IsAgentCommentBusy, value); } }

        private bool __IsAgentHabitBusy = false;
        public bool IsAgentHabitBusy { get { return __IsAgentHabitBusy; } set { Set(() => IsAgentHabitBusy, ref __IsAgentHabitBusy, value); } }

        private bool __IsAgentCustomerBusy = false;
        public bool IsAgentCustomerBusy { get { return __IsAgentCustomerBusy; } set { Set(() => IsAgentCustomerBusy, ref __IsAgentCustomerBusy, value); } }

        private bool __IsAgentDocumentBusy = false;
        public bool IsAgentDocumentBusy { get { return __IsAgentDocumentBusy; } set { Set(() => IsAgentDocumentBusy, ref __IsAgentDocumentBusy, value); } }

        private bool _IsShowAgentCalendar = false;
        public bool IsShowAgentCalendar { get { return _IsShowAgentCalendar; } set { Set(() => IsShowAgentCalendar, ref _IsShowAgentCalendar, value); } }

        private bool _IsAgentCalendarBusy = false;
        public bool IsAgentCalendarBusy { get { return _IsAgentCalendarBusy; } set { Set(() => IsAgentCalendarBusy, ref _IsAgentCalendarBusy, value); } }

        private bool _IsShowAgentCalendarDtl = false;
        public bool IsShowAgentCalendarDtl { get { return _IsShowAgentCalendarDtl; } set { Set(() => IsShowAgentCalendarDtl, ref _IsShowAgentCalendarDtl, value); } }

        private bool __IsShowBooking;
        public bool IsShowBooking { get { return __IsShowBooking; } set { Set(() => IsShowBooking, ref __IsShowBooking, value); } }

        private bool __IsShowBookingDtl = false;
        public bool IsShowBookingDtl { get { return __IsShowBookingDtl; } set { Set(() => IsShowBookingDtl, ref __IsShowBookingDtl, value); } }

        private CRMDashboardAgentIdentityViewModel __CRMDashboardAgentIdentityViewModel;
        public CRMDashboardAgentIdentityViewModel CRMDashboardAgentIdentityViewModel {
            get {
                return __CRMDashboardAgentIdentityViewModel;
            }
        }

        private CRMDashboardAgentCalendarViewModel __CRMDashboardAgentCalendarViewModel;
        public CRMDashboardAgentCalendarViewModel CRMDashboardAgentCalendarViewModel {
            get {
                return __CRMDashboardAgentCalendarViewModel;
            }
        }

        private CRMDashboardBookingViewModel __CRMDashboardBookingViewModel;
        public CRMDashboardBookingViewModel CRMDashboardBookingViewModel {
            get { return __CRMDashboardBookingViewModel; }
        }

        private CRMDashboardAgentAchieveViewModel __CRMDashboardAgentAchieveViewModel;
        public CRMDashboardAgentAchieveViewModel CRMDashboardAgentAchieveViewModel {
            get {

                return __CRMDashboardAgentAchieveViewModel;
            }
        }

        private CRMDashboardAgentIOUViewModel __CRMDashboardAgentIOUViewModel;
        public CRMDashboardAgentIOUViewModel CRMDashboardAgentIOUViewModel {
            get {
                //if (__CRMDashboardAgentIOUViewModel == null) {
                //    __CRMDashboardAgentIOUViewModel = new CRMDashboardAgentIOUViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentIOUViewModel;
            }
        }


        private CRMDashboardAgentCreditViewModel __CRMDashboardAgentCreditViewModel;
        public CRMDashboardAgentCreditViewModel CRMDashboardAgentCreditViewModel {
            get {
                //if (__CRMDashboardAgentCreditViewModel == null) {
                //    __CRMDashboardAgentCreditViewModel = new CRMDashboardAgentCreditViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentCreditViewModel;
            }
        }

        private CRMDashboardAgentExpenseViewModel __CRMDashboardAgentExpenseViewModel;
        public CRMDashboardAgentExpenseViewModel CRMDashboardAgentExpenseViewModel {
            get {
                //if (__CRMDashboardAgentExpenseViewModel == null) {
                //    __CRMDashboardAgentExpenseViewModel = new CRMDashboardAgentExpenseViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentExpenseViewModel;
            }
        }

        private CRMDashboardAgentCheckInViewModel __CRMDashboardAgentCheckInViewModel;
        public CRMDashboardAgentCheckInViewModel CRMDashboardAgentCheckInViewModel {
            get {
                //if (__CRMDashboardAgentCheckInViewModel == null) {
                //    __CRMDashboardAgentCheckInViewModel = new CRMDashboardAgentCheckInViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentCheckInViewModel;
            }
        }

        private CRMDashboardAgentCommentViewModel __CRMDashboardAgentCommentViewModel;
        public CRMDashboardAgentCommentViewModel CRMDashboardAgentCommentViewModel {
            get {
                //if (__CRMDashboardAgentCommentViewModel == null) {
                //    __CRMDashboardAgentCommentViewModel = new CRMDashboardAgentCommentViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentCommentViewModel;
            }
        }

        private CRMDashboardAgentGamblingViewModel __CRMDashboardAgentGamblingViewModel;
        public CRMDashboardAgentGamblingViewModel CRMDashboardAgentGamblingViewModel {
            get {
                if (__CRMDashboardAgentGamblingViewModel == null) {
                    __CRMDashboardAgentGamblingViewModel = new CRMDashboardAgentGamblingViewModel(__repository) { TypeKey = TypeKey };
                }
                return __CRMDashboardAgentGamblingViewModel;
            }
        }

        private CRMDashboardAgentHabitViewModel __CRMDashboardAgentHabitViewModel;
        public CRMDashboardAgentHabitViewModel CRMDashboardAgentHabitViewModel {
            get {
                //if (__CRMDashboardAgentHabitViewModel == null) {
                //    __CRMDashboardAgentHabitViewModel = new CRMDashboardAgentHabitViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentHabitViewModel;
            }
        }

        private CRMDashboardAgentMeetUpViewModel __CRMDashboardAgentMeetUpViewModel;
        public CRMDashboardAgentMeetUpViewModel CRMDashboardAgentMeetUpViewModel {
            get {
                //if (__CRMDashboardAgentMeetUpViewModel == null) {
                //    __CRMDashboardAgentMeetUpViewModel = new CRMDashboardAgentMeetUpViewModel(__repository) { TypeKey = TypeKey };
                //}

                return __CRMDashboardAgentMeetUpViewModel;
            }
        }

        private CRMDashboardAgentCustomerViewModel __CRMDashboardAgentCustomerViewModel;
        public CRMDashboardAgentCustomerViewModel CRMDashboardAgentCustomerViewModel {
            get {
                if (__CRMDashboardAgentCustomerViewModel == null) {
                    __CRMDashboardAgentCustomerViewModel = new CRMDashboardAgentCustomerViewModel(__repository) { TypeKey = TypeKey };
                }
                return __CRMDashboardAgentCustomerViewModel;
            }
        }

        private CRMDashboardAgentDocumentViewModel __CRMDashboardAgentDocumentViewModel;
        public CRMDashboardAgentDocumentViewModel CRMDashboardAgentDocumentViewModel {
            get {
                if (__CRMDashboardAgentDocumentViewModel == null) {
                    __CRMDashboardAgentDocumentViewModel = new CRMDashboardAgentDocumentViewModel(__repository) { TypeKey = TypeKey };
                }
                return __CRMDashboardAgentDocumentViewModel;
            }
        }


        private UcAgentCreditLabelViewModel __UcAgentCreditLabelVM;

        public UcAgentCreditLabelViewModel UcAgentCreditLabelVM {
            get {
                if (__UcAgentCreditLabelVM == null)
                    __UcAgentCreditLabelVM = new UcAgentCreditLabelViewModel();
                return __UcAgentCreditLabelVM;
            }
        }

        private bool __showAgentSummaryAuthButton = true;

        public bool ShowAgentSummaryAuthButton {
            get { return __showAgentSummaryAuthButton; }
            set { Set(() => ShowAgentSummaryAuthButton, ref __showAgentSummaryAuthButton, value); }
        }

        private GetAgentSummaryResult __agentSummaryData = new GetAgentSummaryResult();
        public GetAgentSummaryResult AgentSummaryData {
            get {
                if (__agentSummaryData == null)
                    __agentSummaryData = new GetAgentSummaryResult();

                return __agentSummaryData;
            }

            private set {
                Set(() => AgentSummaryData, ref __agentSummaryData, value);

                if (value != null) {


                    Messenger.Default.Send(new Base.Model.AgentNavigateHistoryRefreshMessage {
                        pAgentCode = GetAgentSummaryRt != null ? GetAgentSummaryRt.pAgentCode : value.wAgentCode
                    });
                }

            }




        }

        private UcAgentLabelViewModel __UcAgentLabelVM;

        public UcAgentLabelViewModel UcAgentLabelVM {
            get {
                if (__UcAgentLabelVM == null) {
                    __UcAgentLabelVM = new UcAgentLabelViewModel();
                }
                return __UcAgentLabelVM;
            }
        }

        private UcDateViewModel __UcTopDateVM;

        public UcDateViewModel UcTopDateVM {
            get {
                if (__UcTopDateVM == null) {
                    __UcTopDateVM = new UcDateViewModel();
                    __UcTopDateVM.IsShowDate = false;
                    __UcTopDateVM.IsShowYear = false;
                    __UcTopDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            __UcTopDateVM.wYearMth = array[1];
                        }
                    } else {
                        __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                    __UcTopDateVM.PropertyChanged += __UcTopDateVM_PropertyChanged;
                }
                return __UcTopDateVM;
            }
        }

        private void __UcTopDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    Preload();
                    break;

                default:
                    break;
            }
        }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMBar == true; } }

        private bool __showCRMRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); } }

        private bool __showCRMTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMTopBar { get { return ShowCRMBar && __showCRMTopBar; } set { Set(() => ShowCRMTopBar, ref __showCRMTopBar, value); } }

        //CRM URL
        private bool __showCRMURLRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLRightBar { get { return ShowCRMURLBar && __showCRMURLRightBar; } set { Set(() => ShowCRMURLRightBar, ref __showCRMURLRightBar, value); } }

        private bool __showCRMURLTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLTopBar { get { return ShowCRMURLBar && __showCRMURLTopBar; } set { Set(() => ShowCRMURLTopBar, ref __showCRMURLTopBar, value); } }

        private bool __showCRMURLBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_SHOW_URL" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMURLBar == true; } }


        private string __CRM_RightBarURL;

        public string CRM_RightBarURL {
            get { return __CRM_RightBarURL; }
            set { Set(() => CRM_RightBarURL, ref __CRM_RightBarURL, value); }
        }

        private string __CRM_TopBarURL;

        public string CRM_TopBarURL {
            get { return __CRM_TopBarURL; }
            set { Set(() => CRM_TopBarURL, ref __CRM_TopBarURL, value); }
        }

        private bool __IsDashboardPopUp = false;
        public bool IsDashboardPopUp {
            get { return __IsDashboardPopUp; }
            set { Set(() => IsDashboardPopUp, ref __IsDashboardPopUp, value); }
        }
        #region Button Visibilty
        private bool __VisSwitchPageBtn = false;
        public bool VisSwitchPageBtn { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? ""); } }

        private Visibility _VisAuthentication = Visibility.Collapsed;
        public Visibility VisAuthentication { get { return _VisAuthentication; } set { Set(() => VisAuthentication, ref _VisAuthentication, value); } }

        private Visibility _VisEditAgent = Visibility.Collapsed;
        public Visibility VisEditAgent { get { return _VisEditAgent; } set { Set(() => VisEditAgent, ref _VisEditAgent, value); } }

        private Visibility _VisNewUnderAgent = Visibility.Collapsed;
        public Visibility VisNewUnderAgent { get { return _VisNewUnderAgent; } set { Set(() => VisNewUnderAgent, ref _VisNewUnderAgent, value); } }

        private Visibility _VisNewAuthorize = Visibility.Collapsed;
        public Visibility VisNewAuthorize { get { return _VisNewAuthorize; } set { Set(() => VisNewAuthorize, ref _VisNewAuthorize, value); } }

        private Visibility _VisWithdrawChipBook = Visibility.Collapsed;
        public Visibility VisWithdrawChipBook { get { return _VisWithdrawChipBook; } set { Set(() => VisWithdrawChipBook, ref _VisWithdrawChipBook, value); } }

        private Visibility _VisGroupMarkerInfo = Visibility.Collapsed;
        public Visibility VisGroupMarkerInfo { get { return _VisGroupMarkerInfo; } set { Set(() => VisGroupMarkerInfo, ref _VisGroupMarkerInfo, value); } }

        private Visibility _VisNewMarker = Visibility.Collapsed;
        public Visibility VisNewMarker { get { return _VisNewMarker; } set { Set(() => VisNewMarker, ref _VisNewMarker, value); } }

        private Visibility _VisSettleTranInstant = Visibility.Collapsed;
        public Visibility VisSettleTranInstant { get { return _VisSettleTranInstant; } set { Set(() => VisSettleTranInstant, ref _VisSettleTranInstant, value); } }

        private Visibility _VisCreateLIMO = Visibility.Collapsed;
        public Visibility VisCreateLIMO { get { return _VisCreateLIMO; } set { Set(() => VisCreateLIMO, ref _VisCreateLIMO, value); } }

        private Visibility _VisNewExp = Visibility.Collapsed;
        public Visibility VisNewExp { get { return _VisNewExp; } set { Set(() => VisNewExp, ref _VisNewExp, value); } }

        private Visibility _VisEditCredit = Visibility.Collapsed;
        public Visibility VisEditCredit { get { return _VisEditCredit; } set { Set(() => VisEditCredit, ref _VisEditCredit, value); } }

        private Visibility _VisLatestSalary = Visibility.Collapsed;
        public Visibility VisLatestSalary { get { return _VisLatestSalary; } set { Set(() => VisLatestSalary, ref _VisLatestSalary, value); } }

        private Visibility _VisNew2ndShareHolderGroup = Visibility.Collapsed;
        public Visibility VisNew2ndShareHolderGroup { get { return _VisNew2ndShareHolderGroup; } set { Set(() => VisNew2ndShareHolderGroup, ref _VisNew2ndShareHolderGroup, value); } }

        private Visibility _VisStoreCTransferTo = Visibility.Collapsed;
        public Visibility VisStoreCTransferTo { get { return _VisStoreCTransferTo; } set { Set(() => VisStoreCTransferTo, ref _VisStoreCTransferTo, value); } }

        private Visibility _VisChipTranConvert = Visibility.Collapsed;
        public Visibility VisChipTranConvert { get { return _VisChipTranConvert; } set { Set(() => VisChipTranConvert, ref _VisChipTranConvert, value); } }

        private Visibility _VisChipTranCurrExchange = Visibility.Collapsed;
        public Visibility VisChipTranCurrExchange { get { return _VisChipTranCurrExchange; } set { Set(() => VisChipTranCurrExchange, ref _VisChipTranCurrExchange, value); } }

        //private string _wDisplay = "N";
        //public string wDisplay { get { return _wDisplay; } set { Set(() => wDisplay, ref _wDisplay, value); } }

        private Visibility _VisAgentAuth = Visibility.Collapsed;
        public Visibility VisAgentAuth { get { return _VisAgentAuth; } set { Set(() => VisAgentAuth, ref _VisAgentAuth, value); } }

        private Visibility _VisShowAdvButton = Visibility.Visible;
        public Visibility VisShowAdvButton { get { return _VisShowAdvButton; } set { Set(() => VisShowAdvButton, ref _VisShowAdvButton, value); } }

        #endregion Button Visibilty
        #endregion

        #region public functions

        public override void Preload() {
            bool _isCorrectParam = false;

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
                __PageAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
                Run_Base_Command(CommandLst.SearchCommand);
                //Run_SearchCommand();
            }
            base.Preload();
        }


        public override void Run_SearchCommand() {
            LoadCRMashboard();

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.AGENTLST:
                    if (base.BaseIsTelB) {
                        CreatePage(typeof(AgentDtlV2View).Module.Name, typeof(AgentDtlV2View).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    } else {
                        CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    }
                    break;

                case "CRMDASH_AGENTINFO":
                case "CRMDASH_AGENTACHIEVE":
                case "CRMDASH_AGENTCHECKIN":
                case "CRMDASH_AGENTCOMMENT":
                case "CRMDASH_AGENTCREDIT":
                case "CRMDASH_AGENTEXPENSE":
                case "CRMDASH_AGENTGAMBLING":
                case "CRMDASH_AGENTHABIT":
                case "CRMDASH_AGENTIOU":
                case "CRMDASH_AGENTMEETUP":
                case "CRMDASH_AGENTCUSTOMER":
                case "CRMDASH_AGENTDOCUMENT":
                case "CRMDASH_AGENTCALENDAR":
                case "CRMDASH_BOOKING":

                    __Authorized = Authorized;

                    Show_Detail(pFunctionCd);
                    break;
                case "AGENT_SUMMARY":

                    if (pActionType == "UPDATE")
                        if ((string)pParam.bData == "CheckIVR") {
                            CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
                                IVRType = IVRType.CHECKING_PWD,
                                pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                                pUpLvlAgentCodeIn = AgentSummaryData.wUpLvlAgentCodeIn,
                                pType = AgentSummaryData.wType
                            });
                        }

                    break;
                case "AGENTDTL":
                    if (base.BaseIsTelB) {
                        CreatePage(typeof(AgentDtlV2View).Module.Name, typeof(AgentDtlV2View).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    } else {
                        CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    }
                    break;


            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Success) {
                LoadCRMashboard();
            }
            //else if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Cancel) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE.ToString() && pRtnType == PopupResultType.Success) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.SETTLEINSTANT && pRtnType == PopupResultType.Success && IsShowPointsStatusDtl) {
            //    LoadPointsStatus();
            //} 
            else if (pFunctionCd == ViewModelCode.AGENTEXT && pRtnType == PopupResultType.Success) {
                LoadCRMashboard();
            } else if (pFunctionCd == ViewModelCode.AGENTIDENTITYLST.ToString()) {
                CRMDashboardAgentIdentityViewModel.Load_AgentIdentity();
            }
        }

        public void LoadCRMashboard() {
            //Load Agent Identity
            IsShowAgentInfoDtl = true;

            AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
            LoadAgentSummary();

            if (__CRMDashboardAgentIdentityViewModel == null) {
                __CRMDashboardAgentIdentityViewModel = new CRMDashboardAgentIdentityViewModel(__repository) { TypeKey = TypeKey };
            }


            CRMDashboardAgentIdentityViewModel.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
            CRMDashboardAgentIdentityViewModel.Load_AgentSummary(GetAgentSummaryRt);

            UcAgentLabelVM.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
            UcAgentCreditLabelVM.wAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;

            CRMDashboardAgentIdentityViewModel.IsShowAgentData = true;

            RaisePropertyChanged("CRMDashboardAgentIdentityViewModel");

        }


        #endregion

        #region private functions


        private void Check_HeaderVis() {
            IsShowAgentInfo = Check_RoleFunction("VIEW", "CRMDASH_AGENTINFO");
            IsShowAgentAchieve = Check_RoleFunction("VIEW", "CRMDASH_AGENTACHIEVE");
            IsShowAgentCheckIn = Check_RoleFunction("VIEW", "CRMDASH_AGENTCHECKIN");
            IsShowAgentIOU = Check_RoleFunction("VIEW", "CRMDASH_AGENTIOU");
            IsShowAgentCredit = Check_RoleFunction("VIEW", "CRMDASH_AGENTCREDIT");
            IsShowAgentGambling = Check_RoleFunction("VIEW", "CRMDASH_AGENTGAMBLING");
            IsShowAgentExpense = Check_RoleFunction("VIEW", "CRMDASH_AGENTEXPENSE");
            IsShowAgentMeetUp = Check_RoleFunction("VIEW", "CRMDASH_AGENTMEETUP");
            IsShowAgentComment = Check_RoleFunction("VIEW", "CRMDASH_AGENTCOMMENT");
            IsShowAgentHabit = Check_RoleFunction("VIEW", "CRMDASH_AGENTHABIT");
            IsShowAgentCustomer = Check_RoleFunction("VIEW", "CRMDASH_AGENTCUSTOMER");
            IsShowAgentDocument = Check_RoleFunction("VIEW", "CRMDASH_AGENTDOCUMENT");
            IsShowAgentCalendar = Check_RoleFunction("VIEW", "CRMDASH_AGENTCALENDAR");
            IsShowBooking = Check_RoleFunction("VIEW", "CRMDASH_BOOKING");

        }
        private void Check_Detail(string DetailTitle) {

            AuthorizedModel _Authorized = __Authorized;
            __Authorized = null;

            if (GetShowStatus(DetailTitle)) {
                Show_Detail(DetailTitle);
            } else {
                Check_ActionCodeProcess("VIEW", null, DetailTitle, _Authorized);
            }
        }

        private bool GetShowStatus(string DetailTitle) {
            bool result = true;

            switch (DetailTitle) {

                case "CRMDASH_AGENTINFO":
                    result = IsShowAgentInfoDtl;

                    break;
                case "CRMDASH_AGENTACHIEVE":
                    result = IsShowAgentAchieveDtl;
                    break;
                case "CRMDASH_AGENTCHECKIN":
                    result = IsShowAgentCheckInDtl;

                    break;
                case "CRMDASH_AGENTIOU":
                    result = IsShowAgentIOUDtl;

                    break;
                case "CRMDASH_AGENTCREDIT":
                    result = IsShowAgentCreditDtl;
                    break;
                case "CRMDASH_AGENTGAMBLING":
                    result = IsShowAgentGamblingDtl;

                    break;
                case "CRMDASH_AGENTEXPENSE":
                    result = IsShowAgentExpenseDtl;

                    break;
                case "CRMDASH_AGENTMEETUP":
                    result = IsShowAgentMeetUpDtl;
                    break;
                case "CRMDASH_AGENTCOMMENT":
                    result = IsShowAgentCommentDtl;
                    break;
                case "CRMDASH_AGENTHABIT":
                    result = IsShowAgentHabitDtl;
                    break;
                case "CRMDASH_AGENTCUSTOMER":
                    result = IsShowAgentCustomerDtl;
                    break;
                case "CRMDASH_AGENTDOCUMENT":
                    result = IsShowAgentDocumentDtl;
                    break;
                case "CRMDASH_AGENTCALENDAR":
                    result = IsShowAgentCalendarDtl;
                    break;
                case "CRMDASH_BOOKING":
                    result = IsShowBookingDtl;
                    break;

            }

            return result;

        }

        private void Show_Detail(string DetailTitle) {
            switch (DetailTitle) {

                case "CRMDASH_AGENTINFO":
                    IsShowAgentInfoDtl = !IsShowAgentInfoDtl;
                    //if (IsShowAgentInfoDtl) {
                    //    CRMDashboardAgentIdentityViewModel.LoadCRMDashboardAgentIdentity(GetAgentSummaryRt);
                    //    CRMDashboardAgentIdentityViewModel.Load_AgentSummary(GetAgentSummaryRt);
                    //    CRMDashboardAgentIdentityViewModel.IsShowAgentData = true;
                    //    this.AgentSummaryData = CRMDashboardAgentIdentityViewModel.AgentSummaryData;

                    //}
                    break;
                case "CRMDASH_AGENTACHIEVE":
                    IsShowAgentAchieveDtl = !IsShowAgentAchieveDtl;
                    if (IsShowAgentAchieveDtl) {
                        if (__CRMDashboardAgentAchieveViewModel == null) {
                            __CRMDashboardAgentAchieveViewModel = new CRMDashboardAgentAchieveViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentAchieveViewModel.LoadCRMDashboardAgentIdentity(GetAgentSummaryRt, AgentSummaryData.wAgentType);
                        CRMDashboardAgentAchieveViewModel.IsShowAgentCompAllStatus = true;
                        CRMDashboardAgentAchieveViewModel.Load_AgentSummary_CompAll();
                        CRMDashboardAgentAchieveViewModel.Load_AgentPerformance();
                        CRMDashboardAgentAchieveViewModel.Load_Agent_Gambling();


                        CRMDashboardAgentAchieveViewModel.UcAgentLabelMDViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        RaisePropertyChanged("CRMDashboardAgentAchieveViewModel");
                    }
                    break;
                case "CRMDASH_AGENTCHECKIN":
                    IsShowAgentCheckInDtl = !IsShowAgentCheckInDtl;
                    if (IsShowAgentCheckInDtl) {
                        if (__CRMDashboardAgentCheckInViewModel == null) {
                            __CRMDashboardAgentCheckInViewModel = new CRMDashboardAgentCheckInViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentCheckInViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        // CRMDashboardAgentCheckInViewModel.UcAgentLabelMDViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        CRMDashboardAgentCheckInViewModel.LoadData();
                        CRMDashboardAgentCheckInViewModel.LastWinLoss_UcPagerVM.PageNum = 1;
                        RaisePropertyChanged("CRMDashboardAgentCheckInViewModel");
                    }
                    break;
                case "CRMDASH_AGENTIOU":
                    IsShowAgentIOUDtl = !IsShowAgentIOUDtl;
                    if (IsShowAgentIOUDtl) {
                        if (__CRMDashboardAgentIOUViewModel == null) {
                            __CRMDashboardAgentIOUViewModel = new CRMDashboardAgentIOUViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentIOUViewModel.LoadData(AgentSummaryData.wAgentCodeIn, AgentSummaryData.wAgentType);
                        CRMDashboardAgentIOUViewModel.UcAgentLabelMDViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        RaisePropertyChanged("CRMDashboardAgentIOUViewModel");
                    }
                    break;
                case "CRMDASH_AGENTCREDIT":
                    IsShowAgentCreditDtl = !IsShowAgentCreditDtl;
                    if (IsShowAgentCreditDtl) {
                        if (__CRMDashboardAgentCreditViewModel == null) {
                            __CRMDashboardAgentCreditViewModel = new CRMDashboardAgentCreditViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentCreditViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        CRMDashboardAgentCreditViewModel.Load_AgentSummary_CreditInfo_V3(AgentSummaryData.wAgentCodeIn, AgentSummaryData.wCreditExpiryDate, AgentSummaryData.wCommCondition);
                        //CRMDashboardAgentCreditViewModel.LoadAgentPaymentSolution(AgentSummaryData.wAgentCodeIn);
                        //CRMDashboardAgentCreditViewModel.Load_AgentSummary_ALLIOUTrace(AgentSummaryData.wAgentCodeIn);
                        //CRMDashboardAgentCreditViewModel.LoadAgentCreditControl(AgentSummaryData.wAgentCodeIn);
                        CRMDashboardAgentCreditViewModel.UcAgentLabelMDViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        RaisePropertyChanged("CRMDashboardAgentCreditViewModel");
                    }
                    break;
                case "CRMDASH_AGENTGAMBLING":
                    IsShowAgentGamblingDtl = !IsShowAgentGamblingDtl;
                    if (IsShowAgentGamblingDtl) {
                        if (__CRMDashboardAgentCreditViewModel == null) {
                            __CRMDashboardAgentCreditViewModel = new CRMDashboardAgentCreditViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentGamblingViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        CRMDashboardAgentGamblingViewModel.IsShowAgentGambling = true;
                        CRMDashboardAgentGamblingViewModel.Load_Agent_Gambling();
                        RaisePropertyChanged("CRMDashboardAgentGamblingViewModel");
                    }
                    break;
                case "CRMDASH_AGENTEXPENSE":
                    IsShowAgentExpenseDtl = !IsShowAgentExpenseDtl;
                    if (IsShowAgentExpenseDtl) {
                        if (__CRMDashboardAgentExpenseViewModel == null) {
                            __CRMDashboardAgentExpenseViewModel = new CRMDashboardAgentExpenseViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentExpenseViewModel.LoadCRMDashboardAgentExpense(AgentSummaryData.wAgentCodeIn, AgentSummaryData.wType);
                        CRMDashboardAgentExpenseViewModel.AgentCard_UcPagerVM.PageNum = 1;
                        RaisePropertyChanged("CRMDashboardAgentExpenseViewModel");
                    }
                    break;
                case "CRMDASH_AGENTMEETUP":
                    IsShowAgentMeetUpDtl = !IsShowAgentMeetUpDtl;
                    if (__CRMDashboardAgentMeetUpViewModel == null) {
                        __CRMDashboardAgentMeetUpViewModel = new CRMDashboardAgentMeetUpViewModel(__repository) { TypeKey = TypeKey };
                    }
                    CRMDashboardAgentMeetUpViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                    CRMDashboardAgentMeetUpViewModel.LoadData();
                    RaisePropertyChanged("CRMDashboardAgentMeetUpViewModel");
                    break;
                case "CRMDASH_AGENTCOMMENT":
                    IsShowAgentCommentDtl = !IsShowAgentCommentDtl;
                    if (__CRMDashboardAgentCommentViewModel == null) {
                        __CRMDashboardAgentCommentViewModel = new CRMDashboardAgentCommentViewModel(__repository) { TypeKey = TypeKey };
                    }
                    CRMDashboardAgentCommentViewModel.wAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                    CRMDashboardAgentCommentViewModel.LoadData();
                    RaisePropertyChanged("CRMDashboardAgentCommentViewModel");
                    break;
                case "CRMDASH_AGENTHABIT":
                    IsShowAgentHabitDtl = !IsShowAgentHabitDtl;
                    if (IsShowAgentHabitDtl) {
                        if (__CRMDashboardAgentHabitViewModel == null) {
                            __CRMDashboardAgentHabitViewModel = new CRMDashboardAgentHabitViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentHabitViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        CRMDashboardAgentHabitViewModel.Load_AgentPerference();
                        RaisePropertyChanged("CRMDashboardAgentHabitViewModel");
                    }
                    break;
                case "CRMDASH_AGENTCUSTOMER":
                    IsShowAgentCustomerDtl = !IsShowAgentCustomerDtl;
                    if (IsShowAgentCustomerDtl) {
                        if (__CRMDashboardAgentCustomerViewModel == null) {
                            __CRMDashboardAgentCustomerViewModel = new CRMDashboardAgentCustomerViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentCustomerViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        //CRMDashboardAgentCustomerViewModel.Check_Detail("SHOWAGENTRELATECUSTOMER");
                        CRMDashboardAgentCustomerViewModel.OnSearchCommand();
                        RaisePropertyChanged("CRMDashboardAgentCustomerViewModel");
                    }
                    break;
                case "CRMDASH_AGENTDOCUMENT":
                    IsShowAgentDocumentDtl = !IsShowAgentDocumentDtl;
                    if (IsShowAgentDocumentDtl) {
                        if (__CRMDashboardAgentDocumentViewModel == null) {
                            __CRMDashboardAgentDocumentViewModel = new CRMDashboardAgentDocumentViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentDocumentViewModel.RowID = AgentSummaryData.RowID;
                        CRMDashboardAgentDocumentViewModel.OnSearchCommand();
                        RaisePropertyChanged("CRMDashboardAgentDocumentViewModel");
                    }
                    break;
                case "CRMDASH_AGENTCALENDAR":
                    IsShowAgentCalendarDtl = !IsShowAgentCalendarDtl;
                    if (IsShowAgentCalendarDtl) {
                        if (__CRMDashboardAgentCalendarViewModel == null) {
                            __CRMDashboardAgentCalendarViewModel = new CRMDashboardAgentCalendarViewModel(__repository) { TypeKey = TypeKey };
                        }
                        CRMDashboardAgentCalendarViewModel.AgentCodeIn = AgentSummaryData.wAgentCodeIn;
                        CRMDashboardAgentCalendarViewModel.AgentCode_Display = AgentSummaryData.wAgentCode_Display;
                        CRMDashboardAgentCalendarViewModel.AgentCName = AgentSummaryData.wCName;
                        CRMDashboardAgentCalendarViewModel.VisUcWeekSchlVM = Visibility.Collapsed;
                        CRMDashboardAgentCalendarViewModel.VisUcWeekSumSchlVM = Visibility.Collapsed;
                        CRMDashboardAgentCalendarViewModel.Load_Agent_Calendar();
                        RaisePropertyChanged("CRMDashboardAgentCalendarViewModel");
                    }
                    break;
                case "CRMDASH_BOOKING":
                    IsShowBookingDtl = !IsShowBookingDtl;
                    if (IsShowBookingDtl) {
                        if (__CRMDashboardBookingViewModel == null) {
                            __CRMDashboardBookingViewModel = new CRMDashboardBookingViewModel(__repository, AgentSummaryData.wAgentCodeIn) { TypeKey = TypeKey };
                            RaisePropertyChanged("CRMDashboardBookingViewModel");
                        }

                        CRMDashboardBookingViewModel.OnSearchCommand();
                    }

                    break;

            }
        }

        private void ChangeShowAgentSummaryAuthButton_ADV() {
            ShowAgentSummaryAuthButton_ADV = !ShowAgentSummaryAuthButton_ADV;
        }

        private void OnAuthCommand() {
            SearchStr = "CheckIVR";
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {

                bActionType = ActionType.UPDATE,
                bData = "CheckIVR"

            }, ViewModelCode.AGENT_SUMMARY);
            SearchStr = "";

        }

        private void OnEditAgentCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'U',
                bActionType = ActionType.EDIT
            }, ViewModelCode.AGENTDTL);
        }

        private void OnEditAgentExtCommand() {

            CreatePopup(typeof(AgentExtView), "", new ModelBase() {
                bRowID = AgentSummaryData.RowID,
                bData = AgentSummaryData,
                bFunctionCd = ViewModelCode.AGENTEXT,
            }, true, ActionType.EDIT);
        }

        //OP#17327 修改戶口記錄里的會籍部搬到查數易 20180320
        private void OnEditAgentExtMembershipCommand() {
            CreatePopup(typeof(AgentExtMembershipView), "", new ModelBase() {
                bRowID = AgentSummaryData.RowID,
                bData = AgentSummaryData,
                bFunctionCd = ViewModelCode.AGENTEXTMEMBERSHIPDTL,
            }, true, ActionType.EDIT);
        }

        private void OnEditAgentIDCommand() {
            CreatePopup(typeof(AgentIdentityLstView), "", new ModelBase() {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                bFunctionCd = ViewModelCode.AGENTIDENTITYLST,
            }, true, ActionType.EDIT);
        }

        private void OnNewUnderAgentCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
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
                    //wIsShareGrp = _data.wIsShareGrp,
                    //wShareLevel = _data.wShareLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            }, ViewModelCode.AGENTLST);
        }

        private void OnNewAuthorizeCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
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
            }, ViewModelCode.AGENTLST);
        }

        private void Call_FinancialCentre() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void Call_GroupMarkerInfo() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.GroupMarkerInfoView", "GROUP_MARKER_INFO", new ModelBase {
                bFlowCd = "GroupMarker",
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn
            }, true, ActionType.NONE, false);
        }

        private void OnAddNewIOUCommand() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTLV2 }, ActionType.INSERT);
            } else {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlView", ViewModelCode.MARKERDTL, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTL }, ActionType.INSERT);
            }
        }

        private void OnSettleTranCommand() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_INSTANT_V2", "") == "Y") {
                CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantV2View", ViewModelCode.SETTLEINSTANTV2, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
            } else {
                CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantView", ViewModelCode.SETTLEINSTANT, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
            }
        }

        private void OnSettleTran_V3Command() {
            CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleInstantV3View", ViewModelCode.SETTLEINSTANT, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
        }

        private void OnStoreCTransferToCommand() {
            CreatePopup(
                typeof(Agent.View.Popup.PopupStoreCTransferToView), "",
                new ModelBase() { bData = AgentSummaryData },
                true,
                ActionType.NONE);
        }

        private void OnCreateLIMOBookingCommand() {
            CreatePopup("RollsMary.Others.dll", "RollsMary.Others.View.LIMOBookingView", "", new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, true, ActionType.NONE);
        }

        private void OnAddNewExpCommand() {
            CreatePage("RollsMary.Expense.dll", "RollsMary.Expense.View.ExpTranLstView", ViewModelCode.EXPTRANLST, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, ActionType.INSERT);
        }

        private void OnEditCreditCommand() {
            CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.CreditDtlView", ViewModelCode.CREDITDTL, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bFunctionCd = ViewModelCode.AGENT_SUMMARY }, ActionType.EDIT);
        }

        private void OnLatestSalaryCommand() {
            CreatePage("RollsMary.Settlement.dll", "RollsMary.Settlement.View.SettleTranComplexLstView", ViewModelCode.SETTLETRANCOMPLEXLST, new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn, bData = UcTopDateVM.wYearMth }, ActionType.EDIT);
        }

        private void OnNew2ndShareHolderGroupCommand() {
            var _data = AgentSummaryData;
            Check_ActionCodeProcess(ActionType.INSERT.ToString(), new EditAgentMessage() {
                RowId = _data.RowID,
                pActionType = 'I',
                bActionType = ActionType.INSERT,
                Key = "New2ndShareHolderGroup",
                Agent = new GetAgent_ByKeyResult() {
                    RowID = _data.RowID,
                    wAgentCode = _data.wAgentCode,
                    wGroupNo = _data.wGroupNo,
                    wAgentCodeIn = _data.wAgentCodeIn,
                    wCName = _data.wCName,
                    wAgentLevel = _data.wAgentLevel,
                    //wIsShareGrp = _data.wIsShareGrp,
                    //wShareLevel = _data.wShareLevel,
                    wShareGrp = _data.wShareGrp,
                    wLineGrp = _data.wLineGrp
                }
            }, ViewModelCode.AGENTLST);
        }

        private void OnChipTranConvertCommand() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.ChipTranConvertView", "CHIPTRANCONVERTVIEW_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }

        private void OnChipTranCurrExchangeCommand() {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.ChipTranCurrExchangeView", "CHIPTRANCURREXCHANGEVIEW_RTN", new FinancialCentreModel {
                bAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                pDisplayType = FinancialDisplayType.ALL
            }, true, ActionType.NONE, false);
        }


        private void ShowHeadingButton() {
            bool __isSHR_InterfaceOn = false;


            if (AgentSummaryData.wType == "AGENT") {
                VisCreateLIMO = VisNewExp = VisNewMarker = VisEditAgent = VisEditCredit = VisNewUnderAgent = VisNewAuthorize = VisWithdrawChipBook = VisLatestSalary = Visibility.Visible;
                VisAuthentication = Visibility.Visible;
                //wDisplay = "N";

                if ((AgentSummaryData.wShareLevel ?? 1).Equals(1) && !AgentSummaryData.wIsShareGrp.Equals("Y")) {
                    VisNew2ndShareHolderGroup = Visibility.Visible;
                } else {
                    VisNew2ndShareHolderGroup = Visibility.Collapsed;
                }
                // Is SHR Interface On
                //bool __isSHR_InterfaceOn = false;
                __isSHR_InterfaceOn = (SysInfo.GetLoginInfoCtrlParam("SHR_MODE") == "Y" && AgentSummaryData.wAgentLevel == 1) ? true : false;
                if (__isSHR_InterfaceOn == true) {
                    VisCreateLIMO = VisNewExp = VisNewMarker = VisEditCredit = VisNewAuthorize = VisWithdrawChipBook = VisLatestSalary = VisStoreCTransferTo =
                    VisSettleTranInstant = VisNew2ndShareHolderGroup = Visibility.Collapsed;
                    VisEditCredit = VisNewUnderAgent = Visibility.Visible;
                } else {
                    VisSettleTranInstant = Visibility.Visible;
                }
            } else if (AgentSummaryData.wType == "STORE") {
                VisEditAgent = VisWithdrawChipBook = Visibility.Visible;
                VisEditCredit = VisNewAuthorize = VisNewUnderAgent = VisStoreCTransferTo = VisLatestSalary = Visibility.Collapsed;
            } else if (AgentSummaryData.wType == "STOREC") {
                VisStoreCTransferTo = VisWithdrawChipBook = Visibility.Visible;
                VisCreateLIMO = VisNewExp = VisNewMarker = VisEditAgent = VisEditCredit = VisNewAuthorize = VisNewUnderAgent = VisLatestSalary = Visibility.Collapsed;
            }


            VisAgentAuth = VisChipTranConvert = Visibility.Visible;
            VisGroupMarkerInfo = AgentSummaryData.wIsExtGrp == 'Y' && !base.IsPopup ? Visibility.Visible : Visibility.Collapsed;

            VisChipTranCurrExchange = SysInfo.mSysTable.Where(w => w.wItemCode == "RATE_CARD").Select(m => m.wValue).FirstOrDefault() == AgentCodeIn ? Visibility.Visible : Visibility.Collapsed;



            if (VisCreateLIMO == Visibility.Collapsed && VisAuthentication == Visibility.Collapsed && VisEditAgent == Visibility.Collapsed && VisNewUnderAgent == Visibility.Collapsed &&
                VisNewAuthorize == Visibility.Collapsed && VisWithdrawChipBook == Visibility.Collapsed && VisNewMarker == Visibility.Collapsed) {
                VisShowAdvButton = Visibility.Collapsed;
                ShowAgentSummaryAuthButton_ADV = true;
            }

            ////Hidden if Popup
            //if (IsDashboardPopUp) {
            //    VisEditAgent =
            //    VisNewUnderAgent =
            //    VisNewAuthorize =
            //    VisNewMarker =
            //    VisSettleTranInstant =
            //    VisLatestSalary =
            //    VisNewExp =
            //    VisEditCredit =
            //    VisNew2ndShareHolderGroup = Visibility.Collapsed;
            //}
        }


        private void ReloadAgentSummaryHtml() {
            //Base.BaseService.GetHtmlRp _rightRp = await GetHtml(new Base.BaseService.GetHtmlRt() { pType = "CRM_BAR_RIGHT_URL", pQueryStr = "?agentCodeIn=" + AgentCodeIn });
            //if (_rightRp != null)
            //    CRM_RightBarHtml = _rightRp.HtmlStr;

            //Base.BaseService.GetHtmlRp _topRp = await GetHtml(new Base.BaseService.GetHtmlRt() { pType = "CRM_BAR_TOP_URL", pQueryStr = "?agentCodeIn=" + AgentCodeIn });
            //if (_topRp != null)
            //    CRM_TopBarHtml = _topRp.HtmlStr;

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

        private void OnRightBarClickCommand() {
            ShowCRMRightBar = !ShowCRMRightBar;
        }

        private void OnTopBarClickCommand() {
            ShowCRMTopBar = !ShowCRMTopBar;
        }

        private void OnRightURLBarClickCommand() {
            ShowCRMURLRightBar = !ShowCRMURLRightBar;
        }

        private void OnTopBarURLClickCommand() {
            ShowCRMURLTopBar = !ShowCRMURLTopBar;
        }


        private void OnSwitchPageCommand() {
            CreatePage(typeof(View.AgentSummaryView).Module.Name,
                              typeof(View.AgentSummaryView).FullName,
                              "AGENT_SUMMARY",
                              new ModelBase() { bRt = GetAgentSummaryRt },
                              ActionType.SWITCH);
        }

        public async void LoadAgentSummary() {

            GetAgentSummaryRp _agentSummaryRp = await __repository.GetAgentSummary(new GetAgentSummaryRt {
                pAgentCodeIn = GetAgentSummaryRt.pAgentCodeIn
            });
            if (_agentSummaryRp.msg == "OK") {
                this.AgentSummaryData = _agentSummaryRp.wData;

                ShowHeadingButton();
            }

        }
        #endregion
    }
}
