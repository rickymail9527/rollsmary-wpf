using RollsMary.VIP.ViewModel.Birthday;
using System;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    /// <summary>
    /// Interaction logic for BirthdayDailyLstView.xaml
    /// </summary>
    public partial class BirthdayDailyLstView : UserControl {
        public BirthdayDailyLstView(DateTime birthday, string calendarType, string region, string approvedStatus, string giftStatus) {
            this.DataContext = new BirthdayDailyLstViewModel(birthday, calendarType, region, approvedStatus, giftStatus);

            InitializeComponent();
        }
    }
}
