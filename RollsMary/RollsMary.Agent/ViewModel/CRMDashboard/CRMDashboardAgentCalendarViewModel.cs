

using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCalendarViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (_UcMthSchlVM != null) {
                _UcMthSchlVM.Cleanup();
            }


            if (_UcWeekSchlVM != null) {
                _UcWeekSchlVM.Cleanup();
            }
            if (_UcDaySchlVM != null) {
                _UcDaySchlVM.Cleanup();
            }

            if (_UcWeekSumSchlVM != null) {
                _UcWeekSumSchlVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCalendarViewModel>(TypeKey);
        }

        #region private properties
        private Service.IAgentRepository __repository;
        #endregion

        //Constructor
        public CRMDashboardAgentCalendarViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;
            SelectChangedRegisterMessage();
            PopupReturnRegisterMessage();

        }

        #region getters and setters

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private string __AgentCode_Display;
        public string AgentCode_Display { get { return __AgentCode_Display; } set { Set(() => AgentCode_Display, ref __AgentCode_Display, value); } }

        private string __AgentCName;
        public string AgentCName { get { return __AgentCName; } set { Set(() => AgentCName, ref __AgentCName, value); } }

        private string _PreCmmdTitle = Lang.global_txtPreMonth;
        public string PreCmmdTitle { get { return _PreCmmdTitle; } set { Set(() => PreCmmdTitle, ref _PreCmmdTitle, value); } }

        private string _NextCmmdTitle = Lang.global_txtNextMonth;
        public string NextCmmdTitle { get { return _NextCmmdTitle; } set { Set(() => NextCmmdTitle, ref _NextCmmdTitle, value); } }

        private string _TxtWeekDate;
        public string TxtWeekDate { get { return _TxtWeekDate; } set { Set(() => TxtWeekDate, ref _TxtWeekDate, value); } }

        private bool _IsAgentCalendarBusy;
        public bool IsAgentCalendarBusy {
            get { return _IsAgentCalendarBusy; }
            set { Set(() => IsAgentCalendarBusy, ref _IsAgentCalendarBusy, value); }
        }

        private bool _IsShowAgentCalendar = true;

        public bool IsShowAgentCalendar {
            get { return _IsShowAgentCalendar; }
            set { Set(() => IsShowAgentCalendar, ref _IsShowAgentCalendar, value); }
        }

        //Busy
        private bool _IsAgentHabitBusy;

        public bool IsAgentHabitBusy {
            get { return _IsAgentHabitBusy; }
            set { Set(() => IsAgentHabitBusy, ref _IsAgentHabitBusy, value); }
        }

        private bool _IsShowCalender;
        public bool IsShowCalender {
            get { return _IsShowCalender; }
            set { Set(() => IsShowCalender, ref _IsShowCalender, value); }
        }

        private bool _IsMonthMode = true;
        public bool IsMonthMode {
            get { return _IsMonthMode; }
            set { Set(() => IsMonthMode, ref _IsMonthMode, value); }
        }

        private Visibility _VisUcMthSchlVM;
        public Visibility VisUcMthSchlVM {
            get { return _VisUcMthSchlVM; }
            set { Set(() => VisUcMthSchlVM, ref _VisUcMthSchlVM, value); }
        }

        private Visibility _VisUcWeekSchlVM = Visibility.Collapsed;
        public Visibility VisUcWeekSchlVM {
            get { return _VisUcWeekSchlVM; }
            set { Set(() => VisUcWeekSchlVM, ref _VisUcWeekSchlVM, value); }
        }

        private Visibility _VisUcDaySchlVM;
        public Visibility VisUcDaySchlVM {
            get { return _VisUcDaySchlVM; }
            set { Set(() => VisUcDaySchlVM, ref _VisUcDaySchlVM, value); }
        }

        private Visibility _VisUcWeekSumSchlVM = Visibility.Collapsed;
        public Visibility VisUcWeekSumSchlVM {
            get { return _VisUcWeekSumSchlVM; }
            set { Set(() => VisUcWeekSumSchlVM, ref _VisUcWeekSumSchlVM, value); }
        }

        private Visibility _VisPopupCalendar = Visibility.Collapsed;
        public Visibility VisPopupCalendar {
            get { return _VisPopupCalendar; }
            set { Set(() => VisPopupCalendar, ref _VisPopupCalendar, value); }
        }

        private Visibility _VisDpStartTime;
        public Visibility VisDpStartTime {
            get { return _VisDpStartTime; }
            set { Set(() => VisDpStartTime, ref _VisDpStartTime, value); }
        }

        private DateTime _StartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        public DateTime StartTime {
            get { return _StartTime; }
            set { Set(() => StartTime, ref _StartTime, value); }
        }

        private DateTime _WeekStartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        public DateTime WeekStartTime {
            get { return _WeekStartTime; }
            set { Set(() => WeekStartTime, ref _WeekStartTime, value); }
        }

        private DateTime _CalendarSelectedDate = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);
        public DateTime CalendarSelectedDate {
            get { return _CalendarSelectedDate; }
            set { Set(() => CalendarSelectedDate, ref _CalendarSelectedDate, value); }
        }

        private UcMonthScheduleViewModel _UcMthSchlVM;
        public UcMonthScheduleViewModel UcMthSchlVM {
            get {
                if (_UcMthSchlVM == null) {
                    _UcMthSchlVM = new UcMonthScheduleViewModel();
                }
                return _UcMthSchlVM;
            }
            set {
                Set(() => UcMthSchlVM, ref _UcMthSchlVM, value);

            }
        }

        private UcFullWeekScheduleViewModel _UcWeekSchlVM;
        public UcFullWeekScheduleViewModel UcWeekSchlVM {
            get {
                if (_UcWeekSchlVM == null) {
                    _UcWeekSchlVM = new UcFullWeekScheduleViewModel();
                }
                return _UcWeekSchlVM;
            }
            set {
                Set(() => UcWeekSchlVM, ref _UcWeekSchlVM, value);

            }
        }

        private UcDayScheduleViewModel _UcDaySchlVM;
        public UcDayScheduleViewModel UcDaySchlVM {
            get {
                if (_UcDaySchlVM == null) {
                    _UcDaySchlVM = new UcDayScheduleViewModel();
                }
                return _UcDaySchlVM;
            }
            set {
                Set(() => UcDaySchlVM, ref _UcDaySchlVM, value);

            }
        }

        private UcWeekSumScheduleViewModel _UcWeekSumSchlVM;
        public UcWeekSumScheduleViewModel UcWeekSumSchlVM {
            get {
                if (_UcWeekSumSchlVM == null) {
                    _UcWeekSumSchlVM = new UcWeekSumScheduleViewModel();
                }
                return _UcWeekSumSchlVM;
            }
            set {
                Set(() => UcWeekSumSchlVM, ref _UcWeekSumSchlVM, value);

            }
        }


        #endregion

        #region Command
        private ICommand _NextCommand;
        public ICommand NextCommand {
            get {
                if (_NextCommand == null) {
                    _NextCommand = new RelayCommand(OnNextCommand);
                }
                return _NextCommand;
            }
        }

        private ICommand _PreCommand;
        public ICommand PreCommand {
            get {
                if (_PreCommand == null) {
                    _PreCommand = new RelayCommand(OnPreCommand);
                }
                return _PreCommand;
            }
        }

        private ICommand _MthCalCommand;
        public ICommand MthCalCommand {
            get {
                if (_MthCalCommand == null) {
                    _MthCalCommand = new RelayCommand(OnMthCalCommand);
                }
                return _MthCalCommand;
            }
        }

        private ICommand _WeekCalCommand;
        public ICommand WeekCalCommand {
            get {
                if (_WeekCalCommand == null) {
                    _WeekCalCommand = new RelayCommand(OnWeekCalCommand);
                }
                return _WeekCalCommand;
            }
        }
        private ICommand _AddCommand;
        public ICommand AddCommand {
            get {
                if (_AddCommand == null) {
                    _AddCommand = new RelayCommand(OnAddCommand);
                }
                return _AddCommand;
            }
        }

        private ICommand _ShowCalendarCommand;
        public ICommand ShowCalendarCommand {
            get {
                if (_ShowCalendarCommand == null) {
                    _ShowCalendarCommand = new RelayCommand(OnShowCalendarCommand);
                }
                return _ShowCalendarCommand;
            }
        }
        #endregion

        #region private function
        private void OnNextCommand() {
            if (StartTime == null) {
                return;
            }

            if (IsMonthMode) {
                DateTime dt = StartTime.AddMonths(1);
                StartTime = dt;
                UcMthSchlVM.StartTime = dt;
            } else {
                if (VisUcWeekSchlVM == Visibility.Visible) {

                    DateTime _weekBegin = WeekStartTime.AddDays(-Convert.ToInt32(WeekStartTime.DayOfWeek));
                    DateTime dt = _weekBegin.AddDays(7);
                    _UcWeekSchlVM.StartTime = dt;
                    UcWeekSumSchlVM.StartTime = dt;
                    WeekStartTime = dt;
                    TxtWeekDate = dt.ToString("D") + " - " + dt.AddDays(6).ToString("D");
                }

            }



        }
        private void OnPreCommand() {
            if (StartTime == null) {
                return;
            }
            if (IsMonthMode) {
                DateTime dt = StartTime.AddMonths(-1);
                StartTime = dt;
                UcMthSchlVM.StartTime = dt;
            } else {
                if (VisUcWeekSchlVM == Visibility.Visible) {
                    DateTime _weekBegin = WeekStartTime.AddDays(-Convert.ToInt32(WeekStartTime.DayOfWeek));
                    DateTime dt = _weekBegin.AddDays(-7);
                    UcWeekSchlVM.StartTime = dt;
                    UcWeekSumSchlVM.StartTime = dt;
                    WeekStartTime = dt;
                    TxtWeekDate = dt.ToString("D") + " - " + dt.AddDays(6).ToString("D");
                }
            }

        }
        private void OnMthCalCommand() {
            VisUcMthSchlVM = Visibility.Visible;
            VisUcDaySchlVM = Visibility.Visible;

            VisUcWeekSchlVM = Visibility.Collapsed;
            VisUcWeekSumSchlVM = Visibility.Collapsed;

            VisPopupCalendar = Visibility.Collapsed;
            VisDpStartTime = Visibility.Visible;

            IsMonthMode = true;

            PreCmmdTitle = Lang.global_txtPreMonth;
            NextCmmdTitle = Lang.global_txtNextMonth;

        }
        private void OnWeekCalCommand() {
            VisUcWeekSchlVM = Visibility.Visible;
            VisUcWeekSumSchlVM = Visibility.Visible;

            VisUcMthSchlVM = Visibility.Collapsed;
            VisUcDaySchlVM = Visibility.Collapsed;

            VisPopupCalendar = Visibility.Visible;
            VisDpStartTime = Visibility.Collapsed;

            IsMonthMode = false;

            PreCmmdTitle = Lang.global_txtPreWeek;
            NextCmmdTitle = Lang.global_txtNextWeek;

            DateTime _start = new DateTime();
            DateTime _end = new DateTime();
            Utils.GetCalendarWeekDate(CalendarSelectedDate, ref _start, ref _end);

            if (string.IsNullOrEmpty(TxtWeekDate)) {
                TxtWeekDate = _start.ToString("D") + " - " + _end.ToString("D");
            }
            UcWeekSchlVM.StartTime = _start;
            UcWeekSumSchlVM.StartTime = _start;

        }

        private void OnAddCommand() {
            Base.BaseService.GetCalendarInfoListResult _model = new Base.BaseService.GetCalendarInfoListResult();
            _model.wStartTime = DateTime.Now;
            _model.wEndTime = DateTime.Now;
            _model.wAgentCodeIn = AgentCodeIn;
            _model.wAgentCode_Display = AgentCode_Display;
            _model.wAgentCName = AgentCName;
            CreatePopup(typeof(Base.View.Popup.PopupScheduleInfoView), "UCSCHEDULEINFO_POPUP", new ModelBase() { bData = _model, bFunctionCd = "UCSCHEDULEINFOVIEW_POPUP", bActionType = ActionType.INSERT }, true, ActionType.INSERT);
        }

        private void OnShowCalendarCommand() {
            IsShowCalender = true;
        }
        private void OnCalendar_SelectedDateChangedCommand() {
            DateTime _start = new DateTime();
            DateTime _end = new DateTime();
            Utils.GetCalendarWeekDate(CalendarSelectedDate, ref _start, ref _end);
            TxtWeekDate = _start.ToString("D") + " - " + _end.ToString("D");
            WeekStartTime = _start;
            UcWeekSchlVM.StartTime = _start;
            UcWeekSumSchlVM.StartTime = _start;
            IsShowCalender = false;
        }

        private void SelectChangedRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<CalendarSelectedMessage>(this, OnSelectionChangedData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<CalendarSelectedMessage>(this, OnSelectionChangedData);

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthCalendarSelectedMessage>(this, OnMthDataSelectionChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthCalendarSelectedMessage>(this, OnMthDataSelectionChanged);

            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MthSchedulerStartTimeChangedMessage>(this, OnStartTimeChanged);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MthSchedulerStartTimeChangedMessage>(this, OnStartTimeChanged);
        }

        private void OnSelectionChangedData(object param) {
            if (param != null && param is CalendarSelectedMessage) {
                CalendarSelectedMessage _message = (CalendarSelectedMessage)param;
                CalendarSelectedDate = _message.pDateTime;
                OnCalendar_SelectedDateChangedCommand();
            }
        }

        private void OnMthDataSelectionChanged(object param) {
            if (param != null && param is MthCalendarSelectedMessage) {
                MthCalendarSelectedMessage _message = (MthCalendarSelectedMessage)param;
                DateTime _dt = _message.pDateTime;
                StartTime = _dt;
                if (UcMthSchlVM != null) {
                    UcMthSchlVM.IsCalendarFormat = _message.pIsCalendarFormat;
                    UcMthSchlVM.StartTime = _dt;
                }
            }
        }
        private void PopupReturnRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<PopupScheduleInfoMessage>(this, OnLoadData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<PopupScheduleInfoMessage>(this, OnLoadData);
        }
        private void OnLoadData(PopupScheduleInfoMessage message) {
            if (message.pActionType == ActionType.INSERT) {
                Load_Agent_Calendar();
            }
        }

        private void OnStartTimeChanged(object param) {
            if (param != null && param is MthSchedulerStartTimeChangedMessage) {
                StartTime = ((MthSchedulerStartTimeChangedMessage)param).pStartTime;
            }
        }

        #endregion

        #region public function
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public void Load_Agent_Calendar() {
            if (UcMthSchlVM != null) {
                UcMthSchlVM.wAgentCodeIn = AgentCodeIn;
                UcMthSchlVM.StartTime = StartTime;
            }

            if (UcWeekSchlVM != null) {
                UcWeekSchlVM.wAgentCodeIn = AgentCodeIn;
                UcWeekSchlVM.StartTime = StartTime;

            }

            if (UcDaySchlVM != null) {
                UcDaySchlVM.wAgentCodeIn = AgentCodeIn;
                UcDaySchlVM.wAgentCName = AgentCName;
                UcDaySchlVM.wAgentCode_Display = AgentCode_Display;
                UcDaySchlVM.StartTime = StartTime;
            }

            if (UcWeekSumSchlVM != null) {
                UcWeekSumSchlVM.wAgentCodeIn = AgentCodeIn;
                UcWeekSumSchlVM.StartTime = StartTime;
            }
        }
        #endregion
    }
}
