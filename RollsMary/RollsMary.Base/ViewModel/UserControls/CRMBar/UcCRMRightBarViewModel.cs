using RollsMary.Share.Global;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMRightBarViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMRightBarViewModel>(TypeKey);
        }

        #region private properties
        private string __wAuthCName = "";
        private string __wAgentCodeIn = "";
        private string __wAuthAgentCodeIn = null;

        private string __AgentType = "";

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

        private UcCRMBarAgentMeetUpViewModel __UcCRMBarAgentMeetUpViewModel;

        public UcCRMBarAgentMeetUpViewModel UcCRMBarAgentMeetUpViewModel {
            get {
                if (__UcCRMBarAgentMeetUpViewModel == null) {
                    __UcCRMBarAgentMeetUpViewModel = new UcCRMBarAgentMeetUpViewModel();
                }
                return __UcCRMBarAgentMeetUpViewModel;
            }
        }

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


        }
        public void LoadAgentCRMBar(string pAgentCodeIn) {
            string _crmBarV2_On = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";

            ShowCRMRightBar = _crmBarV2_On == "Y" ? Visibility.Visible : Visibility.Collapsed;

            if (_crmBarV2_On == "N")
                return;

            UcCRMBarAgentLastActivityViewModel.GetAgentType(pAgentCodeIn);
            UcCRMBarAgentCheckinActivitiesViewModel.LoadAgentCheckInActivities(pAgentCodeIn);
            UcCRMBarAgentFavoriteVIPHotelViewModel.GetAgentFavoriteVIPHotel(pAgentCodeIn);
            UcCRMBarAgentScheduleViewModel.GetAgentAgentSchedule(pAgentCodeIn);
            UcCRMBarAgentCommentRequestViewModel.GetAgentComment(pAgentCodeIn, "R");
            UcCRMBarAgentCommentComplainViewModel.GetAgentComment(pAgentCodeIn, "C");
            UcCRMBarAgentMeetUpViewModel.GetAgentMeetUp(pAgentCodeIn);
            UcCRMBarAgentPreferenceAndInterestViewModel.GetAgentPreferenceAndInterest(pAgentCodeIn);
            UcCRMBarAgentExpensesRecordViewModel.GetAgentShoppingRecord(pAgentCodeIn);
        }


        #endregion 
    }
}
