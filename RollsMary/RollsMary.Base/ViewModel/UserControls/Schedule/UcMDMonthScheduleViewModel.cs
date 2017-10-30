using RollsMary.Base.Model;
using System;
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
        #endregion

        private void StartChangedMessage() {
            if (!_IsFrmCalendar) {
                UcMDMonthScheduleStartTimeChangedMessage _message = new UcMDMonthScheduleStartTimeChangedMessage() { pStartTime = StartTime };
                GalaSoft.MvvmLight.Messaging.Messenger.Default.Send(_message);
            }

        }



    }
}