using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcMDMonthScheduleViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDMonthScheduleViewModel>(TypeKey);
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
            set { Set(() => DateDic, ref _DateDic, value); }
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

        #endregion

        private void StartChangedMessage() {
            if (!_IsFrmCalendar) {
                StartTimeChangedSendMessage(true);
            }

        }

        private void OnTextFocusCommand(object param) {
            if (param is DevExpress.Xpf.Scheduler.Drawing.VisualAppointmentViewInfo && param != null) {

                DateTime _dateSelected = ((DevExpress.Xpf.Scheduler.Drawing.VisualAppointmentViewInfo)param).AppointmentStart;
                if (DateDic == null) {
                    DateDic = new Dictionary<DateTime, int>();
                }
                if (DateDic.ContainsKey(_dateSelected)) {
                    //已經點擊過一次,需要查詢當月的數據
                    DateDic.Clear();
                    StartTimeChangedSendMessage(false);
                } else {
                    if (DateDic != null) {
                        DateDic.Clear();
                    }
                    DateDic.Add(_dateSelected, 1);
                    //查詢當天的數據
                    SingleDateSendMessage(_dateSelected);
                }



            }

        }

        private void StartTimeChangedSendMessage(bool isSelectedDateChaged) {
            UcMDMonthScheduleStartTimeChangedMessage _message = new UcMDMonthScheduleStartTimeChangedMessage() { pStartTime = StartTime, pIsSelectedDateChaged = isSelectedDateChaged };
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
        }

        private void SingleDateSendMessage(DateTime dt) {
            UcMDMonthScheduleSingleDateSelectedMessage _message = new UcMDMonthScheduleSingleDateSelectedMessage() { pCurrDate = dt };
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);

        }



    }
}