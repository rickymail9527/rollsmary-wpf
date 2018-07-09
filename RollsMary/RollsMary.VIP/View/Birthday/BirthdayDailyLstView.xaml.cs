using RollsMary.VIP.ViewModel.Birthday;
using System;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    /// <summary>
    /// Interaction logic for BirthdayDailyLstView.xaml
    /// </summary>
    public partial class BirthdayDailyLstView : UserControl {
        public BirthdayDailyLstView(DateTime birthday) {
            this.DataContext = new BirthdayDailyLstViewModel(birthday);

            InitializeComponent();
        }
    }
}
