using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Share.Global;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMRightBarViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMRightBarViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<AuthorizedMessage>(this, OnSubAuthorized);
        }

        #region private properties
        private string __wAuthCName = "";
        private string __wAgentCodeIn = "";
        private string __wAuthAgentCodeIn = null;

        private string __AgentType = "";

        private AuthorizedModel __pAuthorized = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region getters and setters

        private UcCRMBarAgentLastActivityViewModel __UcCRMBarAgentLastActivityViewModel;
        public UcCRMBarAgentLastActivityViewModel UcCRMBarAgentLastActivityViewModel {
            get {
                if (__UcCRMBarAgentLastActivityViewModel == null) {
                    __UcCRMBarAgentLastActivityViewModel = new UcCRMBarAgentLastActivityViewModel();
                }
                return __UcCRMBarAgentLastActivityViewModel;
            }
        }

        private UcCRMBarAgentCheckinActivitiesViewModel __UcCRMBarAgentCheckinActivitiesViewModel;

        public UcCRMBarAgentCheckinActivitiesViewModel UcCRMBarAgentCheckinActivitiesViewModel {
            get {
                if (__UcCRMBarAgentCheckinActivitiesViewModel == null) {
                    __UcCRMBarAgentCheckinActivitiesViewModel = new UcCRMBarAgentCheckinActivitiesViewModel();
                }
                return __UcCRMBarAgentCheckinActivitiesViewModel;
            }
        }
        private UcCRMBarAgentFavoriteVIPHotelViewModel __UcCRMBarAgentFavoriteVIPHotelViewModel;
        public UcCRMBarAgentFavoriteVIPHotelViewModel UcCRMBarAgentFavoriteVIPHotelViewModel {
            get {
                if (__UcCRMBarAgentFavoriteVIPHotelViewModel == null) {
                    __UcCRMBarAgentFavoriteVIPHotelViewModel = new UcCRMBarAgentFavoriteVIPHotelViewModel();
                }
                return __UcCRMBarAgentFavoriteVIPHotelViewModel;
            }
        }

        private UcCRMBarAgentScheduleViewModel __UcCRMBarAgentScheduleViewModel;
        public UcCRMBarAgentScheduleViewModel UcCRMBarAgentScheduleViewModel {
            get {
                if (__UcCRMBarAgentScheduleViewModel == null) {
                    __UcCRMBarAgentScheduleViewModel = new UcCRMBarAgentScheduleViewModel();
                }
                return __UcCRMBarAgentScheduleViewModel;
            }
        }

        private UcCRMBarAgentConsumptionViewModel __UcCRMBarAgentConsumptionViewModel;
        public UcCRMBarAgentConsumptionViewModel UcCRMBarAgentConsumptionViewModel {
            get {
                if (__UcCRMBarAgentConsumptionViewModel == null) {
                    __UcCRMBarAgentConsumptionViewModel = new UcCRMBarAgentConsumptionViewModel();
                }
                return __UcCRMBarAgentConsumptionViewModel;
            }
        }

        private UcCRMBarAgentScheduleV2ViewModel __UcCRMBarAgentScheduleV2ViewModel;
        public UcCRMBarAgentScheduleV2ViewModel UcCRMBarAgentScheduleV2ViewModel {
            get {
                if (__UcCRMBarAgentScheduleV2ViewModel == null) {
                    __UcCRMBarAgentScheduleV2ViewModel = new UcCRMBarAgentScheduleV2ViewModel();
                }
                return __UcCRMBarAgentScheduleV2ViewModel;
            }
        }

        private UcCRMBarAgentCreditCommisionViewModel __UcCRMBarAgentCreditCommisionViewModel;
        public UcCRMBarAgentCreditCommisionViewModel UcCRMBarAgentCreditCommisionViewModel {
            get {
                if (__UcCRMBarAgentCreditCommisionViewModel == null) {
                    __UcCRMBarAgentCreditCommisionViewModel = new UcCRMBarAgentCreditCommisionViewModel();
                }
                return __UcCRMBarAgentCreditCommisionViewModel;
            }
        }

        private UcCRMRightBarAgentPerformanceViewModel __UcCRMRightBarAgentPerformanceViewModel;
        public UcCRMRightBarAgentPerformanceViewModel UcCRMRightBarAgentPerformanceViewModel {
            get {
                if (__UcCRMRightBarAgentPerformanceViewModel == null) {
                    __UcCRMRightBarAgentPerformanceViewModel = new UcCRMRightBarAgentPerformanceViewModel();
                }
                return __UcCRMRightBarAgentPerformanceViewModel;
            }
        }


        private UcCRMBarAgentCommentViewModel __UcCRMBarAgentCommentRequestViewModel;
        public UcCRMBarAgentCommentViewModel UcCRMBarAgentCommentRequestViewModel {
            get {
                if (__UcCRMBarAgentCommentRequestViewModel == null) {
                    __UcCRMBarAgentCommentRequestViewModel = new UcCRMBarAgentCommentViewModel();
                }
                return __UcCRMBarAgentCommentRequestViewModel;
            }
        }

        private UcCRMBarAgentExpensesRecordViewModel __UcCRMBarAgentExpensesRecordViewModel;

        public UcCRMBarAgentExpensesRecordViewModel UcCRMBarAgentExpensesRecordViewModel {
            get {
                if (__UcCRMBarAgentExpensesRecordViewModel == null) {
                    __UcCRMBarAgentExpensesRecordViewModel = new UcCRMBarAgentExpensesRecordViewModel();
                }
                return __UcCRMBarAgentExpensesRecordViewModel;
            }
        }

        private UcCRMBarAgentCommentViewModel __UcCRMBarAgentCommentComplainViewModel;

        public UcCRMBarAgentCommentViewModel UcCRMBarAgentCommentComplainViewModel {
            get {
                if (__UcCRMBarAgentCommentComplainViewModel == null) {
                    __UcCRMBarAgentCommentComplainViewModel = new UcCRMBarAgentCommentViewModel();
                }
                return __UcCRMBarAgentCommentComplainViewModel;
            }
        }

        private UcCRMBarAgentPreferenceAndInterestViewModel __UcCRMBarAgentPreferenceAndInterestViewModel;

        public UcCRMBarAgentPreferenceAndInterestViewModel UcCRMBarAgentPreferenceAndInterestViewModel {
            get {
                if (__UcCRMBarAgentPreferenceAndInterestViewModel == null) {
                    __UcCRMBarAgentPreferenceAndInterestViewModel = new UcCRMBarAgentPreferenceAndInterestViewModel();
                }
                return __UcCRMBarAgentPreferenceAndInterestViewModel;
            }
        }

        private UcCRMBarCefAgentPreferenceAndInterestViewModel __UcCRMBarCefAgentPreferenceAndInterestViewModel;

        public UcCRMBarCefAgentPreferenceAndInterestViewModel UcCRMBarCefAgentPreferenceAndInterestViewModel
        {
            get
            {
                if (__UcCRMBarCefAgentPreferenceAndInterestViewModel == null)
                {
                    __UcCRMBarCefAgentPreferenceAndInterestViewModel = new UcCRMBarCefAgentPreferenceAndInterestViewModel();
                }
                return __UcCRMBarCefAgentPreferenceAndInterestViewModel;
            }
        }

        private UcCRMBarAgentMeetUpViewModel __UcCRMBarAgentMeetUpViewModel;

        public UcCRMBarAgentMeetUpViewModel UcCRMBarAgentMeetUpViewModel {
            get {
                if (__UcCRMBarAgentMeetUpViewModel == null) {
                    __UcCRMBarAgentMeetUpViewModel = new UcCRMBarAgentMeetUpViewModel();
                }
                return __UcCRMBarAgentMeetUpViewModel;
            }
        }
        //2019-10-23 OP#34366 查數易介面新增禮遇清單
        private UcCRMBarAgentBenefitToListViewModel __UcCRMBarAgentBenefitToListViewModel;
        public UcCRMBarAgentBenefitToListViewModel UcCRMBarAgentBenefitToListViewModel {
            get {
                if (__UcCRMBarAgentBenefitToListViewModel == null) {
                    __UcCRMBarAgentBenefitToListViewModel = new UcCRMBarAgentBenefitToListViewModel();
                }
                return __UcCRMBarAgentBenefitToListViewModel;
            }
        }
        //2019-10-23 OP#34366 查數易介面新增禮遇清單 END

        private Visibility __isCRMRightBar_Visibility = Visibility.Collapsed;
        public Visibility ShowCRMRightBar {
            get { return __isCRMRightBar_Visibility; }
            set { Set(() => ShowCRMRightBar, ref __isCRMRightBar_Visibility, value); }
        }


        #endregion


        #region commands



        #endregion commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
            RegisterAuthorizedMessage();

        }
        public void LoadAgentCRMBar(string pAgentCodeIn) {

            string _crmBarV2_On = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";

            ShowCRMRightBar = _crmBarV2_On == "Y" ? Visibility.Visible : Visibility.Collapsed;

            if (_crmBarV2_On == "N")
                return;
            //if (__pAuthorized == null && pAgentCodeIn != "") {
            //    string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
            //    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, null);

            //    UpdateAuthorized(Authorized);
            //    if (Authorized == null)
            //        pAgentCodeIn = "";
            //}

            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentLastActivityViewModel.GetAgentType(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentCheckinActivitiesViewModel.LoadAgentCheckInActivities(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentFavoriteVIPHotelViewModel.GetAgentFavoriteVIPHotel(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentScheduleViewModel.GetAgentAgentSchedule(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentScheduleV2ViewModel.LoadData(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentCreditCommisionViewModel.GetAgentCredit(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMRightBarAgentPerformanceViewModel.LoadData(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentCommentRequestViewModel.GetAgentComment(pAgentCodeIn, "R"); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentCommentComplainViewModel.GetAgentComment(pAgentCodeIn, "C"); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentMeetUpViewModel.GetAgentMeetUp(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentPreferenceAndInterestViewModel.GetAgentPreferenceAndInterest(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarCefAgentPreferenceAndInterestViewModel.GetAgentPreferenceAndInterest(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentExpensesRecordViewModel.GetAgentShoppingRecord(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentBenefitToListViewModel.GetAgentBenefitList(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { UcCRMBarAgentConsumptionViewModel.LoadData(pAgentCodeIn); });

        }

        public void UpdatePageAgentCodeIn(string pPageAgentCodeIn) {
            __PageAgentCodeIn = pPageAgentCodeIn;
            UcCRMBarAgentLastActivityViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentCheckinActivitiesViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentFavoriteVIPHotelViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentScheduleViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentCommentRequestViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentExpensesRecordViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentCommentComplainViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentPreferenceAndInterestViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarCefAgentPreferenceAndInterestViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentMeetUpViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMRightBarAgentPerformanceViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentCreditCommisionViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentScheduleV2ViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentBenefitToListViewModel.__PageAgentCodeIn = __PageAgentCodeIn;
            UcCRMBarAgentConsumptionViewModel.__PageAgentCodeIn = __PageAgentCodeIn;

        }

        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            UcCRMBarAgentLastActivityViewModel.UcSubHeaderLastCheckinVM.IsShowSub = false;
            UcCRMBarAgentCheckinActivitiesViewModel.IsShowSub = false;
            UcCRMBarAgentFavoriteVIPHotelViewModel.IsShowTab = false;
            UcCRMBarAgentScheduleViewModel.IsShowTab = false;
            UcCRMBarAgentCommentRequestViewModel.IsShowTab = false;
            UcCRMBarAgentExpensesRecordViewModel.IsShowTab = pAuthorized == null ? false : true;
            UcCRMBarAgentCommentComplainViewModel.IsShowTab = pAuthorized == null ? false : true;
            UcCRMBarAgentPreferenceAndInterestViewModel.IsShowTab = false;
            UcCRMBarCefAgentPreferenceAndInterestViewModel.IsShowTab = false;
            UcCRMBarAgentMeetUpViewModel.IsShowTab = false;
            UcCRMRightBarAgentPerformanceViewModel.IsShowTab = false;
            UcCRMBarAgentCreditCommisionViewModel.IsShowTab = false;
            UcCRMBarAgentScheduleV2ViewModel.IsShowTab = false;
            UcCRMBarAgentBenefitToListViewModel.IsShowTab = (LoginInfo.wDept == "CS" || LoginInfo.wDept == "ROOM") ? true : false;
            UcCRMBarAgentConsumptionViewModel.IsShowTab = false;

            UcCRMBarAgentLastActivityViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentCheckinActivitiesViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentFavoriteVIPHotelViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentScheduleViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentCommentRequestViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentExpensesRecordViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentCommentComplainViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentPreferenceAndInterestViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarCefAgentPreferenceAndInterestViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentMeetUpViewModel.UpdateAuthorized(pAuthorized);
            UcCRMRightBarAgentPerformanceViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentCreditCommisionViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentScheduleV2ViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentBenefitToListViewModel.UpdateAuthorized(pAuthorized);
            UcCRMBarAgentConsumptionViewModel.UpdateAuthorized(pAuthorized);

            __pAuthorized = pAuthorized;
        }
        #endregion

        #region "private functions"
        private void RegisterAuthorizedMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<AuthorizedMessage>(this, OnSubAuthorized);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<AuthorizedMessage>(this, OnSubAuthorized);
        }
        private void OnSubAuthorized(AuthorizedMessage pMessage) {
            if (pMessage == null || pMessage.pAuthorized == null) {
                return;
            }
            UcCRMBarAgentLastActivityViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentCheckinActivitiesViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentFavoriteVIPHotelViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentScheduleViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentScheduleV2ViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentCreditCommisionViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMRightBarAgentPerformanceViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentCommentRequestViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentExpensesRecordViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentCommentComplainViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentPreferenceAndInterestViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarCefAgentPreferenceAndInterestViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentMeetUpViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentBenefitToListViewModel.UpdateAuthorized(pMessage.pAuthorized);
            UcCRMBarAgentConsumptionViewModel.UpdateAuthorized(pMessage.pAuthorized);
        }
        #endregion "private functions"
    }
}
