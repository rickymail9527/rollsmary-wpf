using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Drawing;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentScheduleV2ViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentScheduleViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;

        private const string AGENT_ACTIVITY_INTERVAL_DEFAYLT_REC_CODE = "7";
        private const string MANY_RECORDS_DISPLAY = "99+";
        private const int PAGE_SIZE = 20;
        private const string DEFAULT_CATEGORY = "CONTACT";
        private int loadedPages;
        private GetLookUpItemListByTypesResult[] agentActivityGamingRecStatusClrLst;
        private GetLookUpItemListByTypesResult[] agentActivityContactRecStatusClrLst;
        private GetLookUpItemListByTypesResult[] agentActivityBookingRecStatusClrLst;
        private GetLookUpItemListByTypesResult[] agentActivityComplainRecStatusClrLst;
        private GetLookUpItemListByTypesResult[] agentActivityRecStatusLst;
        private GetLookUpItemListByTypesResult[] agentActivityGamingRecStatusLst;
        private GetLookUpItemListByTypesResult[] agentActivityContactRecStatusLst;
        private GetLookUpItemListByTypesResult[] agentActivityBookingRecStatusLst;
        private GetLookUpItemListByTypesResult[] agentActivityComplainRecStatusLst;

        private bool isScheduleTableBusy, isScheduleListBusy;
        private Dictionary<string, SUNCRM_GetAgentActivityCountResult> agentActivityCountResultInMap;
        #endregion private properties
        public UcCRMBarAgentScheduleV2ViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            ShowCalendar_Command = new RelayCommand<object>((param) => ChangeCalendarVisibility());
            ShowScheduleListPaging_Command = new RelayCommand<object>((param) => LoadMoreScheduleList());
            wTitle = Lang.txtSchedule;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-schedule@2x.png";
        }

        #region commands

        private ICommand _ClickLeftCommand;

        public ICommand ClickLeftCommand {
            get {
                if (_ClickLeftCommand == null) {
                    _ClickLeftCommand = new RelayCommand(OnClickLeftCommand);
                }
                return _ClickLeftCommand;
            }
        }

        private ICommand _ClickRightCommand;

        public ICommand ClickRightCommand {
            get {
                if (_ClickRightCommand == null) {
                    _ClickRightCommand = new RelayCommand(OnClickRightCommand);
                }
                return _ClickRightCommand;
            }
        }

        private ICommand _ClickTodayCommand;

        public ICommand ClickTodayCommand {
            get {
                if (_ClickTodayCommand == null) {
                    _ClickTodayCommand = new RelayCommand(OnClickTodayCommand);
                }
                return _ClickTodayCommand;
            }
        }

        private ICommand _PopDateCommand;

        public ICommand PopDateCommand {
            get {
                if (_PopDateCommand == null) {
                    _PopDateCommand = new RelayCommand(OnPopDateCommand);
                }
                return _PopDateCommand;
            }
        }





        private ICommand _CategoryFilterCommand;

        public ICommand CategoryFilterCommand {
            get {
                if (_CategoryFilterCommand == null) {
                    _CategoryFilterCommand = new RelayCommand<object>((param) => OnCategoryFilterCommand(param));
                }
                return _CategoryFilterCommand;
            }
        }


        private RelayCommand<object> __keyLocationCommand;
        public RelayCommand<object> KeyLocationCommand {
            get {
                if (__keyLocationCommand == null) { __keyLocationCommand = new RelayCommand<object>((prarm) => KeyAgentActivityIntervalPress(prarm as string)); }
                return __keyLocationCommand;
            }
        }

        private RelayCommand<object> __keyActivityCommand;
        public RelayCommand<object> KeyActivityCommand {
            get {
                if (__keyActivityCommand == null) { __keyActivityCommand = new RelayCommand<object>((prarm) => KeyActivityPress(prarm as string)); }
                return __keyActivityCommand;
            }
        }

        private ICommand _ShowDetail_Command;

        public ICommand ShowDetail_Command {
            get {
                if (_ShowDetail_Command == null) {
                    _ShowDetail_Command = new RelayCommand<object>((param) => ShowActivityRemark(param as CRMBarScheduleLst));
                }
                return _ShowDetail_Command;
            }
        }
        #endregion commands

        #region getters and setters
        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTitleImage;
        public string wTitleImage {
            get { return __wTitleImage; }
            set {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private string __wBeforeCount;
        public string wBeforeCount {
            get { return __wBeforeCount; }
            set {
                Set(() => wBeforeCount, ref __wBeforeCount, value);
                //UcSubHeaderShowBeforeVM.wSubTitle2 = wBeforeCount;
            }
        }

        private string __wNowCount;
        public string wNowCount {
            get { return __wNowCount; }
            set {
                Set(() => wNowCount, ref __wNowCount, value);
                UcSubHeaderShowNowVM.wSubTitle2 = wNowCount;
            }
        }

        private string __wAfterCount;
        public string wAfterCount {
            get { return __wAfterCount; }
            set {
                Set(() => wAfterCount, ref __wAfterCount, value);
                UcSubHeaderShowAfterVM.wSubTitle2 = wAfterCount;
            }
        }

        private List<BeforeItem> __BeforeList;
        public List<BeforeItem> BeforeList {
            get { return __BeforeList; }
            set {
                Set(() => BeforeList, ref __BeforeList, value);
            }
        }

        private List<NowItem> __NowList;
        public List<NowItem> NowList {
            get { return __NowList; }
            set {
                Set(() => NowList, ref __NowList, value);
            }
        }

        private List<AfterItem> __AfterList;
        public List<AfterItem> AfterList {
            get { return __AfterList; }
            set {
                Set(() => AfterList, ref __AfterList, value);
            }
        }

        private bool __IsPopDate = false;
        public bool IsPopDate {
            get { return __IsPopDate; }
            set {
                Set(() => IsPopDate, ref __IsPopDate, value);
            }
        }

        private DateTime _CurDateTime = DateTime.Today;
        public DateTime CurDateTime {
            get { return _CurDateTime; }
            set {
                Set(() => CurDateTime, ref _CurDateTime, value);
                GetAgentScheduleTable(); IsPopDate = false;
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); if (!value) IsShowLoadingMore = false; } }

        private bool __IsShowBefore = false;
        public bool IsShowBefore { get { return __IsShowBefore; } set { Set(() => IsShowBefore, ref __IsShowBefore, value); } }

        private bool __IsShowNow = false;
        public bool IsShowNow { get { return __IsShowNow; } set { Set(() => IsShowNow, ref __IsShowNow, value); } }

        private bool __IsShowAfter = false;
        public bool IsShowAfter { get { return __IsShowAfter; } set { Set(() => IsShowAfter, ref __IsShowAfter, value); } }

        private bool __IsShowCalendar = true;
        public bool IsShowCalendar { get { return __IsShowCalendar; } set { Set(() => IsShowCalendar, ref __IsShowCalendar, value); } }

        private bool __IsShowLoadingMore = false;
        public bool IsShowLoadingMore { get { return __IsShowLoadingMore; } set { Set(() => IsShowLoadingMore, ref __IsShowLoadingMore, value); } }

        private Visibility __IsShowIntervalInProgressMark = Visibility.Hidden;
        public Visibility IsShowIntervalInProgressMark { get { return __IsShowIntervalInProgressMark; } set { Set(() => IsShowIntervalInProgressMark, ref __IsShowIntervalInProgressMark, value); } }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowBeforeVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowBeforeVM {
            get {
                if (__UcSubHeaderShowBeforeVM == null) {
                    __UcSubHeaderShowBeforeVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowBeforeVM.wSubTitle = Lang.txtSchedule_Before;
                    //__UcSubHeaderShowBeforeVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowBeforeVM.PropertyChanged += __UcSubHeaderShowBeforeVM_PropertyChanged;
                }
                return __UcSubHeaderShowBeforeVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowNowVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowNowVM {
            get {
                if (__UcSubHeaderShowNowVM == null) {
                    __UcSubHeaderShowNowVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowNowVM.wSubTitle = Lang.txtSchedule_Now;
                    __UcSubHeaderShowNowVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowNowVM.PropertyChanged += __UcSubHeaderShowNowVM_PropertyChanged;
                }
                return __UcSubHeaderShowNowVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderShowAfterVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderShowAfterVM {
            get {
                if (__UcSubHeaderShowAfterVM == null) {
                    __UcSubHeaderShowAfterVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderShowAfterVM.wSubTitle = Lang.txtSchedule_After;
                    __UcSubHeaderShowAfterVM.wSubTitle2 = "(0)";
                    __UcSubHeaderShowAfterVM.PropertyChanged += __UcSubHeaderShowAfterVM_PropertyChanged;
                }
                return __UcSubHeaderShowAfterVM;
            }
        }

        private List<CRMBarScheduleTableLst> _ScheduleTableLst;
        public List<CRMBarScheduleTableLst> ScheduleTableLst {
            get { return _ScheduleTableLst; }
            set {
                Set(() => ScheduleTableLst, ref _ScheduleTableLst, value);
                RaisePropertyChanged("ScheduleTableLst");
            }


        }

        private List<CRMBarScheduleLst> _ScheduleLst;
        public List<CRMBarScheduleLst> ScheduleLst {
            get { return _ScheduleLst; }
            set {
                Set(() => ScheduleLst, ref _ScheduleLst, value);
                RaisePropertyChanged("ScheduleLst");
            }
        }

        private List<CRMBarScheduleLst> _ScheduleInPagingLst;
        public List<CRMBarScheduleLst> ScheduleInPagingLst {
            get { return _ScheduleInPagingLst; }
            set {
                Set(() => ScheduleInPagingLst, ref _ScheduleInPagingLst, value);
                RaisePropertyChanged("ScheduleInPagingLst");
            }
        }

        private SUNCRM_GetAgentCalendarResult[] _SUNCRM_GetAgentCalendarResult;
        public SUNCRM_GetAgentCalendarResult[] SUNCRM_GetAgentCalendarResult {
            get { return _SUNCRM_GetAgentCalendarResult; }
            set {
                Set(() => SUNCRM_GetAgentCalendarResult, ref _SUNCRM_GetAgentCalendarResult, value);
            }
        }

        private GetLookUpItemListByTypesResult[] _AgentActivityIntervalLst;
        public GetLookUpItemListByTypesResult[] AgentActivityIntervalLst {
            get { return _AgentActivityIntervalLst; }
            set {
                Set(() => AgentActivityIntervalLst, ref _AgentActivityIntervalLst, value);
                RaisePropertyChanged("AgentActivityIntervalLst");
            }
        }


        private GetLookUpItemListByTypesResult __AgentActivityInterval;
        public GetLookUpItemListByTypesResult AgentActivityInterval {
            get { return __AgentActivityInterval; }
            set {
                Set(() => AgentActivityInterval, ref __AgentActivityInterval, value);
            }
        }




        private List<ScheduleActivityLst> _ActivityDataLst;
        public List<ScheduleActivityLst> ActivityDataLst {
            get { return _ActivityDataLst; }
            set {
                Set(() => ActivityDataLst, ref _ActivityDataLst, value);
                RaisePropertyChanged("Activity");
            }
        }


        private ScheduleActivityLst __ActivityData;
        public ScheduleActivityLst ActivityData {
            get { return __ActivityData; }
            set {
                Set(() => ActivityData, ref __ActivityData, value);

            }
        }



        private string __wYear;
        public string wYear {
            get { return __wYear; }
            set {
                Set(() => wYear, ref __wYear, value);
            }
        }

        private string __wMonth;
        public string wMonth {
            get { return __wMonth; }
            set {
                Set(() => wMonth, ref __wMonth, value);
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private string _wGamingCount;
        public string wGamingCount {
            get { return _wGamingCount; }
            set {
                Set(() => wGamingCount, ref _wGamingCount, value);
            }
        }

        private string _wContactCount;
        public string wContactCount {
            get { return _wContactCount; }
            set {
                Set(() => wContactCount, ref _wContactCount, value);
            }
        }

        private string _wBookingCount;
        public string wBookingCount {
            get { return _wBookingCount; }
            set {
                Set(() => wBookingCount, ref _wBookingCount, value);
            }
        }

        private string _wComplainCount;
        public string wComplainCount {
            get { return _wComplainCount; }
            set {
                Set(() => wComplainCount, ref _wComplainCount, value);
            }
        }

        private int _TotalInProgressGaming;
        public int TotalInProgressGaming {
            get { return _TotalInProgressGaming; }
            set {
                Set(() => TotalInProgressGaming, ref _TotalInProgressGaming, value);
                RaisePropertyChanged("sTotalInProgressGaming");
                RaisePropertyChanged("IsShowGamingBadge");
            }
        }
        public string sTotalInProgressGaming {
            get { if (_TotalInProgressGaming > 99) return MANY_RECORDS_DISPLAY; else return _TotalInProgressGaming.ToString(); }
        }
        public bool IsShowGamingBadge {
            get { return _TotalInProgressGaming > 0; }
        }

        private int _TotalInProgressContact;
        public int TotalInProgressContact {
            get { return _TotalInProgressContact; }
            set {
                Set(() => TotalInProgressContact, ref _TotalInProgressContact, value);
                RaisePropertyChanged("sTotalInProgressContact");
                RaisePropertyChanged("IsShowContactBadge");
            }
        }
        public string sTotalInProgressContact {
            get { if (_TotalInProgressContact > 99) return MANY_RECORDS_DISPLAY; else return _TotalInProgressContact.ToString(); }
        }
        public bool IsShowContactBadge {
            get { return _TotalInProgressContact > 0; }
        }

        private int _TotalInProgressBooking;
        public int TotalInProgressBooking {
            get { return _TotalInProgressBooking; }
            set {
                Set(() => TotalInProgressBooking, ref _TotalInProgressBooking, value);
                RaisePropertyChanged("sTotalInProgressBooking");
                RaisePropertyChanged("IsShowBookingBadge");
            }
        }
        public string sTotalInProgressBooking {
            get { if (_TotalInProgressBooking > 99) return MANY_RECORDS_DISPLAY; else return _TotalInProgressBooking.ToString(); }
        }
        public bool IsShowBookingBadge {
            get { return _TotalInProgressBooking > 0; }
        }

        private int _TotalInProgressComplain;
        public int TotalInProgressComplain {
            get { return _TotalInProgressComplain; }
            set {
                Set(() => TotalInProgressComplain, ref _TotalInProgressComplain, value);
                RaisePropertyChanged("sTotalInProgressComplain");
                RaisePropertyChanged("IsShowComplainBadge");
            }
        }
        public string sTotalInProgressComplain {
            get { if (_TotalInProgressComplain > 99) return MANY_RECORDS_DISPLAY; else return _TotalInProgressComplain.ToString(); }
        }
        public bool IsShowComplainBadge {
            get { return _TotalInProgressComplain > 0; }
        }


        private Brush _BadgeBgColor = Brushes.Red;
        public Brush BadgeBgColor {
            get { return _BadgeBgColor; }
            set {
                Set(() => BadgeBgColor, ref _BadgeBgColor, value);
            }
        }

        private Brush _BadgeFgColor = Brushes.White;
        public Brush BadgeFgColor {
            get { return _BadgeFgColor; }
            set {
                Set(() => BadgeFgColor, ref _BadgeFgColor, value);
            }
        }

        private CRMBarScheduleTableLst _curCRMBarScheduleTableLst;
        public CRMBarScheduleTableLst curCRMBarScheduleTableLst {
            get { return _curCRMBarScheduleTableLst; }
            set {
                Set(() => curCRMBarScheduleTableLst, ref _curCRMBarScheduleTableLst, value);
            }
        }

        private string _wCategoryFilterStr;
        public string wCategoryFilterStr {
            get { return _wCategoryFilterStr; }
            set {
                bool bSame = (_wCategoryFilterStr != null && value == null) || (_wCategoryFilterStr == null && value != null) || !_wCategoryFilterStr.Equals(value) ? false : true;
                Set(() => wCategoryFilterStr, ref _wCategoryFilterStr, value);
                OnSelectDateComand(bSame, false);
            }
        }

        public bool IsPopupAgentActivityIntervalList { get { return (IsFocusAgentActivityIntervalBtn || IsFocusAgentActivityIntervalLst) && !__isLockAgentActivityIntervalPopup; } }



        private bool __isFocusAgentActivityIntervalBtn = false;
        public bool IsFocusAgentActivityIntervalBtn {
            get { return __isFocusAgentActivityIntervalBtn; }
            set {
                Set(() => IsFocusAgentActivityIntervalBtn, ref __isFocusAgentActivityIntervalBtn, value);
                RaisePropertyChanged("IsPopupAgentActivityIntervalList");
            }
        }

        private bool __isFocusAgentActivityIntervalLst = false;
        public bool IsFocusAgentActivityIntervalLst {
            get { return __isFocusAgentActivityIntervalLst; }
            set {
                Set(() => IsFocusAgentActivityIntervalLst, ref __isFocusAgentActivityIntervalLst, value);
                RaisePropertyChanged("IsPopupAgentActivityIntervalList");
            }
        }

        private bool __isLockAgentActivityIntervalPopup = false;
        public bool IsLockLocationPopup {
            get { return __isLockAgentActivityIntervalPopup; }
            set { Set(() => IsLockLocationPopup, ref __isLockAgentActivityIntervalPopup, value); }
        }

        private int __AgentActivityIntervalIndex = 0;
        public int AgentActivityIntervalIndex { get { return __AgentActivityIntervalIndex; } set { Set(() => AgentActivityIntervalIndex, ref __AgentActivityIntervalIndex, value); } }

        private string __SelectedAgentActivityIntervalTitle;
        public string SelectedAgentActivityIntervalTitle {
            get { return __SelectedAgentActivityIntervalTitle; }
            set {
                Set(() => SelectedAgentActivityIntervalTitle, ref __SelectedAgentActivityIntervalTitle, value);
                if (!string.IsNullOrEmpty(wCategoryFilterStr))
                    OnSelectDateComand(false, false);

            }
        }
        /// <summary>
        /// ///////////
        /// </summary>
        /// 
        public bool IsPopupActivityList { get { return (IsFocusActivityBtn || IsFocusActivityLst) && !__isLockActivityPopup; } }



        private bool __isFocusActivityBtn = false;
        public bool IsFocusActivityBtn {
            get { return __isFocusActivityBtn; }
            set {
                Set(() => IsFocusActivityBtn, ref __isFocusActivityBtn, value);
                RaisePropertyChanged("IsPopupActivityList");
            }
        }

        private bool __isFocusActivityLst = false;
        public bool IsFocusActivityLst {
            get { return __isFocusActivityLst; }
            set {
                Set(() => IsFocusActivityLst, ref __isFocusActivityLst, value);
                RaisePropertyChanged("IsPopupActivityList");
            }
        }

        private bool __isLockActivityPopup = false;
        public bool IsLockActivityPopup {
            get { return __isLockActivityPopup; }
            set { Set(() => IsLockActivityPopup, ref __isLockActivityPopup, value); }
        }

        private int __ActivityDataIndex = 0;
        public int ActivityDataIndex { get { return __ActivityDataIndex; } set { Set(() => ActivityDataIndex, ref __ActivityDataIndex, value); } }


        private DateTime __SelectedDate;
        public DateTime SelectedDate {
            get { return __SelectedDate; }
            set {
                Set(() => SelectedDate, ref __SelectedDate, value);

            }
        }

        #endregion

        #region public functions
        public RelayCommand<object> ShowDtl_Command { get; private set; }

        public RelayCommand<object> ShowCalendar_Command { get; private set; }

        public RelayCommand<object> ShowScheduleListPaging_Command { get; private set; }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam == null) {
                __Authorized = Authorized;
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                Show_Detail(pFunctionCd);
            } else {
                if (pParam.bData.GetType() == typeof(CRMBarScheduleLst)) {
                    var data = ((CRMBarScheduleLst)pParam.bData);
                    data.IsShowDetail = false;
                    data.IsShowRemark = true;
                }
            }
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions
        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 
                case "SHOWTAB":
                    if (!IsShowTab) {
                        AuthorizedModel _Authorized = __Authorized;
                        string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                        Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    } else {
                        Show_Detail(DetailTitle);
                    }
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }

        private void ChangeCalendarVisibility() {
            IsShowCalendar = !IsShowCalendar;
        }

        private void LoadMoreScheduleList() {
            OnSelectDateComand(true, true);
        }
        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {
                // 個人資料
                case "SHOWTAB":
                case "CRMBAR_SCHEDULE":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        LoadData(wAgentCodeIn);
                    }
                    break;

                case "SHOWBEFORE":
                    IsShowBefore = !IsShowBefore;

                    break;

                case "SHOWNOW":
                    IsShowNow = !IsShowNow;

                    break;
                case "SHOWAFTER":
                    IsShowAfter = !IsShowAfter;

                    break;



            }
        }
        public void LoadData(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;
            if (IsShowTab) {
                GetLookUpItemListByTypes();
                GetAgentScheduleTable();
                this.AgentActivityInterval = AgentActivityIntervalLst.Where(r => r.RecCode.Equals(AGENT_ACTIVITY_INTERVAL_DEFAYLT_REC_CODE)).FirstOrDefault();
                this.SelectedAgentActivityIntervalTitle = AgentActivityInterval?.Title;
                new Task(() => { GetAgentScheduleList(); wCategoryFilterStr = DEFAULT_CATEGORY; }).Start();
            }
        }

        private void GetLookUpItemListByTypes() {
            var lookUpItemRt = new GetLookUpItemListByTypesRt();
            lookUpItemRt.pRecTypes = string.Format("|{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}|", LookupType.AGENT_ACTIVITY_INTERVAL, LookupType.AGENT_ACTIVITY_GAMING_CLR, LookupType.AGENT_ACTIVITY_CONTACT_CLR, LookupType.AGENT_ACTIVITY_BOOKING_CLR, LookupType.AGENT_ACTIVITY_COMPLAIN_CLR, LookupType.AGENT_ACTIVITY_GAMING_STATUS, LookupType.AGENT_ACTIVITY_CONTACT_STATUS, LookupType.AGENT_ACTIVITY_BOOKING_STATUS, LookupType.AGENT_ACTIVITY_COMPLAIN_STATUS);
            var lookUpItemRp = __repository.GetLookUpItemListByTypes(lookUpItemRt);
            if (lookUpItemRp.wResult != null) {
                AgentActivityIntervalLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_INTERVAL];
                agentActivityGamingRecStatusClrLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_GAMING_CLR];
                agentActivityContactRecStatusClrLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_CONTACT_CLR];
                agentActivityBookingRecStatusClrLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_BOOKING_CLR];
                agentActivityComplainRecStatusClrLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_COMPLAIN_CLR];
                agentActivityGamingRecStatusLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_GAMING_STATUS];
                agentActivityContactRecStatusLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_CONTACT_STATUS];
                agentActivityBookingRecStatusLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_BOOKING_STATUS];
                agentActivityComplainRecStatusLst = lookUpItemRp.wResult[LookupType.AGENT_ACTIVITY_COMPLAIN_STATUS];
            }
        }
        public async void GetAgentScheduleTable() {
            IsBusy = true;
            isScheduleTableBusy = true;
            DateTime _FrmDate = CurDateTime.AddDays(-3).Date;
            DateTime _ToDate = CurDateTime.AddDays(+3).Date;

            this.wYear = _FrmDate.Year.ToString();
            this.wMonth = GetMonth(_FrmDate.Month.ToString());

            SUNCRM_GetAgentCalendarRt _rt = new SUNCRM_GetAgentCalendarRt() {
                pAgentCodeIn = wAgentCodeIn,
                pDateFrom = _FrmDate,
                pDateTo = _ToDate

            };

            try {
                SUNCRM_GetAgentCalendarRp _rtn = await __repository.SUNCRM_GetAgentCalendarAsync(_rt);

                this.SUNCRM_GetAgentCalendarResult = _rtn?.wLst;
                List<CRMBarScheduleTableLst> _tbLst = new List<CRMBarScheduleTableLst>();
                List<SUNCRM_GetAgentCalendarResult> relatedResultList;
                DateTime today = DateTime.Today;
                CRMBarScheduleTableLst scheduleTable;
                for (int i = 0; i < 7; i++) {
                    scheduleTable = new CRMBarScheduleTableLst();
                    scheduleTable.wDate = _FrmDate.AddDays(i);
                    scheduleTable.wIsToday = scheduleTable.wDate == today;
                    scheduleTable.wWeekDay = GetWeekDay(scheduleTable.wDate.DayOfWeek);
                    scheduleTable.wDay = scheduleTable.wDate.Day.ToString();
                    scheduleTable.IsShowLeft = (i == 0);
                    scheduleTable.IsShowRight = (i == 6);
                    relatedResultList = _SUNCRM_GetAgentCalendarResult.Where(r => {
                        var bBeforeEndDate = r.SubType.Equals(CRM_Schedule_SubType.BOOKING_HOTEL);
                        DateTime? recordEndDate;
                        if (bBeforeEndDate) {
                            recordEndDate = r.EndDate?.AddDays(-1);
                        } else {
                            recordEndDate = r.EndDate;
                        }
                        var bOnlyStartDate = r.ActivityType.Equals(CRM_Schedule_Type.CONTACT) || r.ActivityType.Equals(CRM_Schedule_Type.COMPLAIN) || (r.ActivityType.Equals(CRM_Schedule_Type.BOOKING) && !bBeforeEndDate); return (bOnlyStartDate && DateTime.Compare(r.StartDate, scheduleTable.wDate) == 0) || (!bOnlyStartDate && r.StartDate <= scheduleTable.wDate && ((recordEndDate == null && scheduleTable.wDate <= today) || (recordEndDate != null && recordEndDate >= scheduleTable.wDate)));
                    }).GroupBy(r => new { r.ActivityType, r.SubType }).Select(r => r.First()).ToList();
                    foreach (var r in relatedResultList) {
                        switch (r.ActivityType) {
                            case CRM_Schedule_Type.GAMING:
                                switch (r.SubType) {
                                    case CRM_Schedule_SubType.GAMING_GAMING:
                                        scheduleTable.wIsGaming = true;
                                        break;
                                    case CRM_Schedule_SubType.GAMING_POKER:
                                        scheduleTable.wIsPoker = true;
                                        break;
                                }
                                break;
                            case CRM_Schedule_Type.CONTACT:
                                switch (r.SubType) {
                                    case CRM_Schedule_SubType.CONTACT_MD:
                                    case CRM_Schedule_SubType.CONTACT_VIP:
                                    case CRM_Schedule_SubType.CONTACT_PIT:
                                    case CRM_Schedule_SubType.CONTACT_CREDIT:
                                    case CRM_Schedule_SubType.CONTACT_OTHER:
                                    case CRM_Schedule_SubType.CONTACT_MEETUP:
                                        scheduleTable.wIsContact = true;
                                        break;
                                }
                                break;
                            case CRM_Schedule_Type.BOOKING:
                                switch (r.SubType) {
                                    case CRM_Schedule_SubType.BOOKING_LIMO:
                                        scheduleTable.wIsLimo = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_HOTEL:
                                        scheduleTable.wIsHotel = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_TICKET:
                                        scheduleTable.wIsTicket = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_RESTAURANT:
                                        scheduleTable.wIsRestaurant = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_HELICOPTER:
                                        scheduleTable.wIsHelicopter = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_PLANE:
                                        scheduleTable.wIsFlight = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_FERRY:
                                        scheduleTable.wIsFerry = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_PRIVATEPLANE:
                                        scheduleTable.wIsFlight = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_LEADINGSERVICE:
                                        scheduleTable.wIsStarService = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_CHECKINSERVICE:
                                        scheduleTable.wIsCheckinService = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_PICKUPSERVICE:
                                        scheduleTable.wIsPickupService = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_TOURGUIDE:
                                        scheduleTable.wIsStarService = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_YACHT:
                                        scheduleTable.wIsYacht = true;
                                        break;
                                    case CRM_Schedule_SubType.BOOKING_TRAIN:
                                        scheduleTable.wIsTrain = true;
                                        break;
                                }
                                break;
                            case CRM_Schedule_Type.COMPLAIN:
                                switch (r.SubType) {
                                    case CRM_Schedule_SubType.COMPLAIN_COMPLAINT:
                                        scheduleTable.wIsComplain = true;
                                        break;
                                    case CRM_Schedule_SubType.COMPLAIN_ADVICE:
                                        scheduleTable.wIsAdvice = true;
                                        break;
                                    case CRM_Schedule_SubType.COMPLAIN_REQUEST:
                                        scheduleTable.wIsRequest = true;
                                        break;
                                }
                                break;
                        }
                    }
                    _tbLst.Add(scheduleTable);
                }
                this.ScheduleTableLst = _tbLst;



            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                isScheduleTableBusy = false;
                if (!isScheduleListBusy)
                    IsBusy = false;
            }
            if (ScheduleTableLst != null) {
                curCRMBarScheduleTableLst = ScheduleTableLst[3];
                (from p in this.ScheduleTableLst select p).ToList()
                    .ForEach(x => { x.wHeadColor = "#cfe4fc"; x.wBackColor = "Transparent"; });
                curCRMBarScheduleTableLst.wHeadColor = "#b6c7d9";
                curCRMBarScheduleTableLst.wBackColor = "#daebeb";
            }
        }

        private void GetAgentScheduleList() {
            isScheduleListBusy = true;
            int interval;
            if (!Int32.TryParse(this.AgentActivityInterval.RecCode, out interval)) {
                interval = 0;
            }
            SUNCRM_GetAgentActivityCountRt _rt = new SUNCRM_GetAgentActivityCountRt() {
                pAgentCodeIn = wAgentCodeIn,
                pInterval = interval,
                pUserID = LoginInfo.wUserRid ?? 0
            };

            try {
                SUNCRM_GetAgentActivityCountRp _rtn = __repository.SUNCRM_GetAgentActivityCount(_rt);
                agentActivityCountResultInMap = _rtn?.wResult;
                if (agentActivityCountResultInMap != null) {
                    var gamingResult = agentActivityCountResultInMap[CRM_Schedule_Type.GAMING];
                    var contactResult = agentActivityCountResultInMap[CRM_Schedule_Type.CONTACT];
                    var bookingResult = agentActivityCountResultInMap[CRM_Schedule_Type.BOOKING];
                    var complainResult = agentActivityCountResultInMap[CRM_Schedule_Type.COMPLAIN];

                    this.wGamingCount = Lang.txtInOutPlace + " (" + (gamingResult.Total > 99 ? MANY_RECORDS_DISPLAY : gamingResult.Total.ToString()) + ")";
                    TotalInProgressGaming = gamingResult.InProgressTotal;

                    this.wContactCount = Lang.txtContect + " (" + (contactResult.Total > 99 ? MANY_RECORDS_DISPLAY : contactResult.Total.ToString()) + ")";
                    TotalInProgressContact = contactResult.InProgressTotal;

                    this.wBookingCount = Lang.global_txtShowAgentSummaryOrderService + " (" + (bookingResult.Total > 99 ? MANY_RECORDS_DISPLAY : bookingResult.Total.ToString()) + ")";
                    TotalInProgressBooking = bookingResult.InProgressTotal;

                    this.wComplainCount = Lang.txtComplain_Request + " (" + (complainResult.Total > 99 ? MANY_RECORDS_DISPLAY : complainResult.Total.ToString()) + ")";
                    TotalInProgressComplain = complainResult.InProgressTotal;
                } else {
                    this.wGamingCount = Lang.txtInOutPlace + " (0)";
                    TotalInProgressGaming = 0;

                    this.wContactCount = Lang.txtContect + " (0)";
                    TotalInProgressContact = 0;

                    this.wBookingCount = Lang.global_txtShowAgentSummaryOrderService + " (0)";
                    TotalInProgressBooking = 0;

                    this.wComplainCount = Lang.txtComplain_Request + " (0)";
                    TotalInProgressComplain = 0;
                }
                IsShowIntervalInProgressMark = TotalInProgressGaming > 0 || TotalInProgressContact > 0 || TotalInProgressBooking > 0 || TotalInProgressComplain > 0 ? Visibility.Visible : Visibility.Hidden;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                isScheduleListBusy = false;
                if (!isScheduleTableBusy)
                    IsBusy = false;
            }
        }
        private void OnSelectDateComand(bool bSameCategoryFilter, bool bLoadMore) {
            new Task(() => {
                IsBusy = true;
                try {
                    List<CRMBarScheduleLst> _lst = new List<CRMBarScheduleLst>();

                    int interval;
                    if (!Int32.TryParse(this.AgentActivityInterval.RecCode, out interval)) {
                        interval = 0;
                    }
                    var countResult = agentActivityCountResultInMap[wCategoryFilterStr];
                    if (!bSameCategoryFilter)
                        loadedPages = 0;
                    else if (bLoadMore)
                        loadedPages++;
                    int pageNum, pageSize;
                    if (bSameCategoryFilter && !bLoadMore) {
                        pageNum = 0;
                        pageSize = (loadedPages + 1) * PAGE_SIZE;
                    } else {
                        pageNum = loadedPages;
                        pageSize = PAGE_SIZE;
                    }
                    SUNCRM_GetAgentActivityListRt rt = new SUNCRM_GetAgentActivityListRt() {
                        pSearchKey = countResult.SearchKey,
                        pPageNum = pageNum,
                        pPageSize = pageSize
                    };

                    var rp = __repository.SUNCRM_GetAgentActivityList(rt);
                    if (rp?.msg == null || !rp.msg.Equals("OK") || !rp.RedisKeyExist) {
                        GetAgentScheduleList();
                        rt.pSearchKey = agentActivityCountResultInMap?[wCategoryFilterStr]?.SearchKey;
                    }

                    if (agentActivityCountResultInMap != null) {
                        rp = __repository.SUNCRM_GetAgentActivityList(rt);
                        if (rp?.msg == null || !rp.msg.Equals("OK")) {
                            ShowMessage(DialogType.Error, "GetAgentActivityList fail.");
                            return;
                        } else if (!rp.RedisKeyExist) {
                            ShowMessage(DialogType.Error, "Retry GetAgentActivityList fail.");
                        } else {
                            var agentScheduleLst = rp?.wLst;

                            string sRecStatus;
                            bool isInProgress, isGaming;
                            GetLookUpItemListByTypesResult[] recStatusList;
                            switch (wCategoryFilterStr) {
                                case CRM_Schedule_Type.GAMING:
                                    recStatusList = agentActivityGamingRecStatusLst;
                                    break;
                                case CRM_Schedule_Type.CONTACT:
                                    recStatusList = agentActivityContactRecStatusLst;
                                    break;
                                case CRM_Schedule_Type.BOOKING:
                                    recStatusList = agentActivityBookingRecStatusLst;
                                    break;
                                case CRM_Schedule_Type.COMPLAIN:
                                    recStatusList = agentActivityComplainRecStatusLst;
                                    break;
                                default:
                                    recStatusList = null;
                                    break;
                            }
                            foreach (var item in agentScheduleLst) {
                                sRecStatus = item.ShowStatus;
                                isGaming = item.ActivityType.Equals(CRM_Schedule_Type.GAMING);
                                isInProgress = ((isGaming && !sRecStatus.Equals(CRM_Schedule_RecStatus.AGENT_ACTIVITY_REC_STATUS_GAMING_CLOSED_STATUS)) ||
                                (!isGaming && !sRecStatus.Equals(CRM_Schedule_RecStatus.AGENT_ACTIVITY_REC_STATUS_CLOSED_STATUS))) &&
                                !sRecStatus.Equals(CRM_Schedule_RecStatus.AGENT_ACTIVITY_REC_STATUS_CANCEL_STATUS);
                                _lst.Add(new CRMBarScheduleLst {
                                    wStartDate = item.StartTimestamp.ToString(ConstantString.STR_DATE_MONTH_AND_DAY),
                                    wStartTime = item.StartTimestamp.ToString(ConstantString.STR_DATE_HOURMIN),
                                    wEndDate = item.EndTimestamp == null ? string.Empty : item.EndTimestamp.Value.ToString(ConstantString.STR_DATE_MONTH_AND_DAY),
                                    wEndTime = item.EndTimestamp == null ? string.Empty : item.EndTimestamp.Value.ToString(ConstantString.STR_DATE_HOURMIN),
                                    wIsShowEndDateTime = !item.ActivityType.Equals(CRM_Schedule_Type.CONTACT),
                                    wIsPast = ((item.StartTimestamp == null && item.EndTimestamp == null) || DateTime.Now > item.StartTimestamp),
                                    wType = item.SubType,
                                    wTypeImage = GetImg(item.ActivityType, item.SubType),
                                    wTitle = item.Title,
                                    wDesc = item.SubTitle,
                                    wRemark = item.Remark,
                                    wStatus = recStatusList?.Where(r => r.RecCode.Equals(sRecStatus)).Select(r => r.Title).FirstOrDefault(),
                                    wStatusColor = GetStatusColor(sRecStatus),
                                    wIsInProgress = isInProgress ? System.Windows.Visibility.Visible : System.Windows.Visibility.Hidden,
                                    wFreeExpandFlag = item.FreeExpandFlag == 1 ? true : false,
                                    wIsHiddenPlay = item.IsHiddenPlay

                                });
                            }
                            if (ScheduleInPagingLst == null || !bSameCategoryFilter || !bLoadMore) {
                                ScheduleInPagingLst = _lst;
                            } else {
                                var pagingList = new List<CRMBarScheduleLst>(ScheduleInPagingLst);
                                pagingList.AddRange(_lst);
                                ScheduleInPagingLst = pagingList;
                            }

                            if (countResult.Total <= ScheduleInPagingLst.Count)
                                IsShowLoadingMore = false;
                            else if (!IsShowLoadingMore) {
                                IsShowLoadingMore = true;
                            }
                        }
                    }
                } finally {
                    IsBusy = false;
                }

            }).Start();

        }
        private void OnClickLeftCommand() {
            CurDateTime = CurDateTime.AddDays(-7);

        }

        private void OnClickRightCommand() {

            CurDateTime = CurDateTime.AddDays(7);

        }

        private void OnClickTodayCommand() {

            CurDateTime = DateTime.Now;

        }


        private void OnPopDateCommand() {

            this.IsPopDate = !this.IsPopDate;
        }



        private void OnCategoryFilterCommand(object pFilter) {
            this.wCategoryFilterStr = pFilter.ToString();
        }



        void __UcSubHeaderShowBeforeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWBEFORE");
                    break;
            }
        }

        void __UcSubHeaderShowNowVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWNOW");
                    break;
            }
        }

        void __UcSubHeaderShowAfterVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWAFTER");
                    break;
            }
        }

        private string GetWeekDay(DayOfWeek pWeekDay) {
            string _rtn = "";

            switch (pWeekDay) {
                case DayOfWeek.Monday:
                    return Lang.txtCalender_Monday;
                case DayOfWeek.Tuesday:
                    return Lang.txtCalender_Tuesday;
                case DayOfWeek.Wednesday:
                    return Lang.txtCalender_Wednesday;
                case DayOfWeek.Thursday:
                    return Lang.txtCalender_Thursday;
                case DayOfWeek.Friday:
                    return Lang.txtCalender_Friday;
                case DayOfWeek.Saturday:
                    return Lang.txtCalender_Saturday;
                case DayOfWeek.Sunday:
                    return Lang.txtCalender_Sunday;
                default:
                    break;
            }

            return _rtn;


        }

        private string GetMonth(string pMonth) {
            string _rtn = "";

            switch (pMonth) {
                case "1":
                    _rtn = Lang.txtJanuary;
                    break;
                case "2":
                    _rtn = Lang.txtFebruary;
                    break;
                case "3":
                    _rtn = Lang.txtMarch;
                    break;
                case "4":
                    _rtn = Lang.txtApril;
                    break;
                case "5":
                    _rtn = Lang.txtMay;
                    break;
                case "6":
                    _rtn = Lang.txtJune;
                    break;
                case "7":
                    _rtn = Lang.txtJuly;
                    break;
                case "8":
                    _rtn = Lang.txtAugust;
                    break;
                case "9":
                    _rtn = Lang.txtSeptember;
                    break;
                case "10":
                    _rtn = Lang.txtOctober;
                    break;
                case "11":
                    _rtn = Lang.txtNovember;
                    break;
                case "12":
                    _rtn = Lang.txtDecember;
                    break;
                default:
                    break;
            }

            return _rtn;


        }

        private string GetImg(string pActivityType, string pSubType) {
            string _rtn = "";
            string ImgPath = "pack://application:,,,/RollsMary.Share;component/Resources/Images/";
            switch (pActivityType) {
                case CRM_Schedule_Type.GAMING:
                    switch (pSubType) {
                        case CRM_Schedule_SubType.GAMING_GAMING:
                            _rtn = ImgPath + "Calendar_Gaming.png";
                            break;
                        case CRM_Schedule_SubType.GAMING_POKER:
                            _rtn = ImgPath + "Calendar_Poker.png";
                            break;
                    }
                    break;
                case CRM_Schedule_Type.CONTACT:
                    switch (pSubType) {
                        case CRM_Schedule_SubType.CONTACT_MD:
                        case CRM_Schedule_SubType.CONTACT_VIP:
                        case CRM_Schedule_SubType.CONTACT_PIT:
                        case CRM_Schedule_SubType.CONTACT_CREDIT:
                        case CRM_Schedule_SubType.CONTACT_OTHER:
                        case CRM_Schedule_SubType.CONTACT_MEETUP:
                            _rtn = ImgPath + "Calendar_Contact.png";
                            break;
                    }
                    break;
                case CRM_Schedule_Type.BOOKING:
                    switch (pSubType) {
                        case CRM_Schedule_SubType.BOOKING_LIMO:
                            _rtn = ImgPath + "Calendar_Car.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_HOTEL:
                            _rtn = ImgPath + "Calendar_Hotel.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_TICKET:
                            _rtn = ImgPath + "Calendar_Ticket.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_RESTAURANT:
                            _rtn = ImgPath + "Calendar_Restaurant.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_HELICOPTER:
                            _rtn = ImgPath + "Calendar_Helicopter.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_PLANE:
                            _rtn = ImgPath + "Calendar_Flight.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_FERRY:
                            _rtn = ImgPath + "Calendar_Ferry.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_PRIVATEPLANE:
                            _rtn = ImgPath + "Calendar_Flight.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_LEADINGSERVICE:
                            _rtn = ImgPath + "Calendar_Star.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_CHECKINSERVICE:
                            _rtn = ImgPath + "Calendar_Vip.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_PICKUPSERVICE:
                            _rtn = ImgPath + "Calendar_Car.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_TOURGUIDE:
                            _rtn = ImgPath + "Calendar_Star.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_YACHT:
                            _rtn = ImgPath + "Calendar_Yacht.png";
                            break;
                        case CRM_Schedule_SubType.BOOKING_TRAIN:
                            _rtn = ImgPath + "Calendar_Train.png";
                            break;
                    }
                    break;
                case CRM_Schedule_Type.COMPLAIN:
                    switch (pSubType) {
                        case CRM_Schedule_SubType.COMPLAIN_COMPLAINT:
                            _rtn = ImgPath + "Calendar_Complaints.png";
                            break;
                        case CRM_Schedule_SubType.COMPLAIN_ADVICE:
                            _rtn = ImgPath + "Calendar_Advice.png";
                            break;
                        case CRM_Schedule_SubType.COMPLAIN_REQUEST:
                            _rtn = ImgPath + "Calendar_Request.png";
                            break;
                    }
                    break;
            }
            return _rtn;
        }


        private string GetStatusColor(string pStatus) {
            string _rtn = "";

            /*

            離場 = 綠
            在場 = 紅
            待處理 = 紅
            處理中 = 黃
            已確認 = 綠
            未確認 = 紅
            未開始 = 紅
            未領取 = 紅
            已領取 = 綠
            已完成 = 綠

            紅 : E49394, 綠 : 8ABF78. 黃 : E4B75D  , 3隻色, 
            如果status 的文字mapping 唔到的, 就統一用紅色

            */
            GetLookUpItemListByTypesResult[] recStatusList;
            switch (wCategoryFilterStr) {
                case CRM_Schedule_Type.GAMING:
                    recStatusList = agentActivityGamingRecStatusClrLst;
                    break;
                case CRM_Schedule_Type.CONTACT:
                    recStatusList = agentActivityContactRecStatusClrLst;
                    break;
                case CRM_Schedule_Type.BOOKING:
                    recStatusList = agentActivityBookingRecStatusClrLst;
                    break;
                case CRM_Schedule_Type.COMPLAIN:
                    recStatusList = agentActivityComplainRecStatusClrLst;
                    break;
                default:
                    recStatusList = null;
                    break;
            }
            _rtn = recStatusList?.Where(r => r.RecCode.Equals(pStatus)).Select(r => r.Title).FirstOrDefault();
            if (_rtn == null) {
                switch (pStatus) {
                    case null:
                        _rtn = "Transparent";
                        break;
                    default:
                        _rtn = "#E49394";
                        break;

                }
            }
            return _rtn;
        }

        private void KeyAgentActivityIntervalPress(string pKey) {
            if (AgentActivityIntervalLst != null) {
                switch (pKey) {
                    case "Enter":
                        if (AgentActivityInterval != null) {
                            SelectedAgentActivityIntervalTitle = AgentActivityInterval.Title;
                            GetAgentScheduleList();
                            OnSelectDateComand(true, false);

                        }

                        IsFocusAgentActivityIntervalBtn = false;
                        IsFocusAgentActivityIntervalLst = false;
                        //RaisePropertyChanged("IsPopupList");
                        break;

                    case "Btn_GotFocus":
                        IsFocusAgentActivityIntervalBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusAgentActivityIntervalBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusAgentActivityIntervalLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusAgentActivityIntervalLst = false;
                        break;

                    default:
                        break;
                }
            }
        }


        private void KeyActivityPress(string pKey) {
            if (ActivityDataLst != null) {
                switch (pKey) {
                    case "Down":
                        if (!IsPopupActivityList) {


                            ActivityDataIndex = -1;
                        }
                        if (ActivityDataIndex >= ActivityDataLst.Count) {
                            ActivityDataIndex = ActivityDataLst.Count;
                        } else {
                            ActivityDataIndex = ActivityDataIndex + 1;
                        }
                        break;
                    case "Up":
                        if (ActivityDataIndex > 0) {
                            ActivityDataIndex = ActivityDataIndex - 1;
                        }
                        break;
                    case "Enter":
                        if (ActivityData != null) {
                            // wLocationName = LocationData.wLocationName;
                            CurDateTime = ActivityData.wDate;

                        }

                        IsFocusActivityBtn = false;
                        IsFocusActivityLst = false;
                        //RaisePropertyChanged("IsPopupList");
                        break;

                    case "Btn_GotFocus":
                        IsFocusActivityBtn = true;
                        break;
                    case "Btn_LostFocus":
                        IsFocusActivityBtn = false;
                        break;
                    case "Lst_GotFocus":
                        IsFocusActivityLst = true;
                        break;
                    case "Lst_LostFocus":
                        IsFocusActivityLst = false;
                        break;

                    default:
                        break;
                }
            }
        }

        private void ShowActivityRemark(CRMBarScheduleLst activity) {
            if (activity.IsShowRemark) {
                activity.IsShowDetail = true;
                activity.IsShowRemark = false;
            } else if (activity.wFreeExpandFlag) {
                activity.IsShowDetail = false;
                activity.IsShowRemark = true;
            } else {
                AuthorizedModel _Authorized = __Authorized;
                string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                Check_ActionCodeProcess("VIEW", new ModelBase() { bData = activity }, _crmBarFunctionCd, _Authorized);
            }
        }
        #endregion private functions
    }


}
