using DevExpress.XtraScheduler;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcMDMonthScheduleViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            // GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MDMthSchedulerSelectionChangedMessage>(this, OnSelectionChangedMessage);

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDMonthScheduleViewModel>(TypeKey);
        }

        public UcMDMonthScheduleViewModel() {

        }

        public override void Preload() {
            // GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<MDMthSchedulerSelectionChangedMessage>(this, OnSelectionChangedMessage);
            // GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<MDMthSchedulerSelectionChangedMessage>(this, OnSelectionChangedMessage);
            base.Preload();
        }


        #region getter and setter 
        private ObservableCollection<ScheduleModel> _ScheduleLst = new ObservableCollection<ScheduleModel>();
        public ObservableCollection<ScheduleModel> ScheduleLst {
            get { return _ScheduleLst; }
            set { Set(() => ScheduleLst, ref _ScheduleLst, value); }
        }

        private DateTime _StartTime = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1);


        /// <summary>
        /// 控件顯示的月份
        /// </summary>
        public DateTime StartTime {
            get { return _StartTime; }
            set {
                Set(() => StartTime, ref _StartTime, value);
                StartChangedMessage();
            }
        }

        private bool _IsFrmCalendar = false;
        public bool IsFrmCalendar {
            get { return _IsFrmCalendar; }
            set { Set(() => IsFrmCalendar, ref _IsFrmCalendar, value); }
        }

        private Dictionary<DateTime, int> _DateDic;

        public Dictionary<DateTime, int> DateDic {
            get { return _DateDic; }
            set {
                Set(() => DateDic, ref _DateDic, value);
            }
        }

        private RelayCommand<object> __TextFocusCommand;
        public RelayCommand<object> TextFocusCommand {
            get {
                if (__TextFocusCommand == null) {
                    __TextFocusCommand = new RelayCommand<object>((param) => OnTextFocusCommand(param));
                }
                return __TextFocusCommand;
            }
        }

        private string _SelectionColor = "#FFFFFF";
        public string SelectionColor {
            get { return _SelectionColor; }
            set {
                Set(() => SelectionColor, ref _SelectionColor, value);
                if (_SelectionColor == "#FFFFFF") {
                    SelectionOpacity = 0;
                    if (_DateDic != null) {
                        _DateDic.Clear();
                    }
                } else {
                    SelectionOpacity = 0.7;
                }
            }
        }
        public string BaseParentTypeKey { get; set; }

        private double _SelectionOpacity = 0;
        public double SelectionOpacity {
            get { return _SelectionOpacity; }
            set { Set(() => SelectionOpacity, ref _SelectionOpacity, value); }
        }

        //Used to disable horizontal scroll bar
        private TimeInterval _limitInterval = new TimeInterval() { Start = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1), End = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1).AddMonths(1).AddDays(-1) };
        public TimeInterval LimitInterval {
            get { return _limitInterval; }
            set { Set(() => LimitInterval, ref _limitInterval, value); }
        }

        #endregion

        private void StartChangedMessage() {
            if (!_IsFrmCalendar) {
                StartTimeChangedSendMessage(true);
            } else {
                //Used to disable horizontal scroll bar
                LimitInterval = new TimeInterval() { Start = StartTime, End = new DateTime(StartTime.Year, StartTime.Month, 1).AddMonths(1).AddDays(-1) };
            }

        }

        private void OnTextFocusCommand(object param) {
            if (param != null) {
                DateTime _dateSelected = new DateTime();
                if (param is DevExpress.Xpf.Scheduler.Drawing.VisualAppointmentViewInfo) {
                    _dateSelected = ((DevExpress.Xpf.Scheduler.Drawing.VisualAppointmentViewInfo)param).AppointmentStart;

                } else if (param is DevExpress.Xpf.Scheduler.Drawing.VisualTimeCellBaseContent) {
                    _dateSelected = ((DevExpress.Xpf.Scheduler.Drawing.VisualTimeCellBaseContent)param).IntervalStart;

                }

                OnSelectionChanged(_dateSelected, Guid.NewGuid());
            }


        }

        private void OnSelectionChanged(DateTime _dt, Guid pGuid) {
            if (DateDic == null) {
                DateDic = new Dictionary<DateTime, int>();
            }
            if (DateDic.ContainsKey(_dt)) {
                //已經點擊過一次,需要查詢當月的數據
                DateDic.Clear();
                SelectionColor = "#FFFFFF";
                StartTimeChangedSendMessage(false);

            } else {
                if (DateDic != null) {
                    DateDic.Clear();
                }
                DateDic.Add(_dt, 1);
                SelectionColor = "#C4D3F1";
                //查詢當天的數據
                SingleDateSendMessage(_dt, pGuid);

            }
        }

        private void StartTimeChangedSendMessage(bool isSelectedDateChaged) {
            UcMDMonthScheduleStartTimeChangedMessage _message = new UcMDMonthScheduleStartTimeChangedMessage() { pStartTime = StartTime, pIsSelectedDateChaged = isSelectedDateChaged };
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
        }

        private void SingleDateSendMessage(DateTime dt, Guid pGuid) {
            UcMDMonthScheduleSingleDateSelectedMessage _message = new UcMDMonthScheduleSingleDateSelectedMessage() { pCurrDate = dt, pGuid = pGuid, pBaseParentTypeKey = this.BaseParentTypeKey };
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);

        }

        private void OnSelectionChangedMessage(MDMthSchedulerSelectionChangedMessage _message) {
            if (_message != null) {
                OnSelectionChanged(_message.wStartDate, _message.pGuid);
            }


        }

        public void LoadSelectionChanged(DateTime _dt, Guid pGuid) {
            OnSelectionChanged(_dt, pGuid);
        }




    }
}