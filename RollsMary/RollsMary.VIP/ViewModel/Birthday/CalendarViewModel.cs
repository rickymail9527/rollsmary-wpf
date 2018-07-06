using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.CRM.Controls;
using System;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class CalendarViewModel : MvvmObserver {
        private DateTime __selectedDate;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst {
            get { return __calendarDateLst; }
        }

        public void Calendar_ItemsChanged(object sender, RoutedPropertyChangedEventArgs<ReadOnlyObservableCollection<CalendarItem>> e) {
            this.__calendarDateLst = e.NewValue;
        }
    }
}
