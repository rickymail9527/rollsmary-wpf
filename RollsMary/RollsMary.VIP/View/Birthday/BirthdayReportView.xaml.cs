using RollsMary.VIP.ViewModel.Birthday;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    public partial class BirthdayReportView : UserControl {
        public BirthdayReportView() {
            this.DataContext = new BirthdayReportViewModel();

            InitializeComponent();
        }
    }
}
