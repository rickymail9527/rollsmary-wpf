using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using System;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.Poker.ViewModel {
    public sealed class PokerEventViewModel : MvvmObserver {

        private PokerEventCalendarViewModel __calendarVM;
        public PokerEventCalendarViewModel CalendarVM {
            get { return __calendarVM ?? (__calendarVM = new PokerEventCalendarViewModel()); }
        }


        public PokerEventViewModel() {
            CalendarVM.PropertyChanged += CalendarVM_PropertyChanged;
            this.Set_CommandEnable(CommandLst.CloseCommand, false);
        }

        private void CalendarVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(CalendarVM.SelectedDate):
                    //   BirthdayLstVM.SetBirthday(CalendarVM.SelectedDate);
                    break;
                default:
                    break;
            }
        }

        //private void BirthdayLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case nameof(BirthdayLstVM.CalendarType):
        //            CalendarVM.SetCalendarType(BirthdayLstVM.CalendarType);
        //            break;
        //        default:
        //            break;
        //    }
        //}

        private void BirthdayLstVM_Saved(object sender, EventArgs e) {
            this.CalendarVM.LoadData();
        }

        //public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
        //    this.CalendarVM.LoadData();
        //    this.BirthdayLstVM.LoadData();
        //}

        public void OnLoaded(object sender, RoutedEventArgs e) {
        }

        //public void OnUnloaded(object sender, RoutedEventArgs e) {
        //    this.BirthdayLstVM.Cleanup();
        //}

    }
}
