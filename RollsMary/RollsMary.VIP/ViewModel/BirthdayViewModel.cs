using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.VIP.ViewModel.Birthday;
using System.ComponentModel;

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

            this.Set_CommandEnable(CommandLst.CloseCommand, false);
        }

        private void CalendarVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case nameof(CalendarVM.SelectedDate):
                    BirthdayLstVM.SetBirthday(CalendarVM.SelectedDate);
                    break;
                default:
                    break;
            }
        }

        private void BirthdayLstVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {

        }
    }
}
