using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.VIP.ViewModel.Birthday;
using System;
using System.ComponentModel;
using System.Windows;

namespace RollsMary.VIP.ViewModel {
    public sealed class BirthdayViewModel : MvvmObserver {
        private CalendarViewModel __calendarVM;
        public CalendarViewModel CalendarVM {
            get { return __calendarVM ?? (__calendarVM = new CalendarViewModel()); }
        }

        private BirthdayLstViewModel __birthdayLstVM;
        public BirthdayLstViewModel BirthdayLstVM {
            get { return __birthdayLstVM ?? (__birthdayLstVM = new BirthdayLstViewModel()); }
        }

        public BirthdayViewModel() {
            CalendarVM.PropertyChanged += CalendarVM_PropertyChanged;
            BirthdayLstVM.PropertyChanged += BirthdayLstVM_PropertyChanged;
            BirthdayLstVM.Saved += BirthdayLstVM_Saved;

            this.Set_CommandEnable(CommandLst.CloseCommand, false);
        }

        private void CalendarVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(CalendarVM.SelectedDate):
                    BirthdayLstVM.SetBirthday(CalendarVM.SelectedDate);
                    break;
                case nameof(CalendarVM.SelectedRegion):
                    BirthdayLstVM.SetRegion(CalendarVM.SelectedRegion);
                    break;
                default:
                    break;
            }
        }

        private void BirthdayLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(BirthdayLstVM.CalendarType):
                    CalendarVM.SetCalendarType(BirthdayLstVM.CalendarType);
                    break;
                default:
                    break;
            }
        }

        private void BirthdayLstVM_Saved(object sender, EventArgs e) {
            this.CalendarVM.LoadData();
        }

        public void RefreshDataButton_Click(object sender, RoutedEventArgs e) {
            this.CalendarVM.LoadData();
            this.BirthdayLstVM.LoadData();
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
        }

        public void OnUnloaded(object sender, RoutedEventArgs e) {
            this.BirthdayLstVM.Cleanup();
        }
    }
}
