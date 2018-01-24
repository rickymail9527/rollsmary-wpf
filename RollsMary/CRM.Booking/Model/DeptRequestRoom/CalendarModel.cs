using Microstar.Navigator.MvvmSharp;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.Model {
    public class CalendarModel : MvvmObserver {
        public CalendarModel(DateTime yearMonth) {
            this.YearMonth = yearMonth;
        }

        public bool IsToday => this.Date == DateTime.Now.Date;
        // 不是同一個月的日期IsInactive = True
        public bool IsInactive => this.Date.Year != this.YearMonth.Year || this.Date.Month != this.YearMonth.Month;

        // 當前年月，用來判斷當前日期是否在些年月中
        private DateTime __yearMonth;
        public DateTime YearMonth {
            private get { return __yearMonth; }
            set {
                if (this.SetValue(ref __yearMonth, value)) {
                    this.NotifyPropertyChanged(nameof(IsInactive));
                }
            }
        }

        private DateTime __date;
        public DateTime Date {
            get { return __date.Date; }
            set {
                if (SetValue(ref __date, value.Date)) {
                    this.NotifyPropertyChanged(nameof(IsToday));
                    this.NotifyPropertyChanged(nameof(IsInactive));
                }
            }
        }

        private ScheduleModel __schedule;
        public ScheduleModel Schedule {
            get { return __schedule ?? (__schedule = new ScheduleModel()); }
        }

        private ObservableCollection<SpecialDayModel> __specialDay;
        public ObservableCollection<SpecialDayModel> SpecialDay {
            get {
                if (__specialDay == null) {
                    __specialDay = new ObservableCollection<SpecialDayModel>();
                    __specialDay.CollectionChanged += (sender, e) => this.NotifyPropertyChanged(nameof(this.SpecialDayTitle));
                }

                return __specialDay;
            }
        }

        public string SpecialDayTitle => string.Join("\n", this.SpecialDay.Skip(2).Select(item => item.Title));
    }
}
