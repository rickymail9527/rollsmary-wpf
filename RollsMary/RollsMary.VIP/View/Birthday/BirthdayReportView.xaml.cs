using RollsMary.VIP.ViewModel.Birthday;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    /// <summary>
    /// Interaction logic for GiftLstView.xaml
    /// </summary>
    public partial class BorthdayReportView : UserControl {
        public BorthdayReportView() {
            this.DataContext = new BirthdayReportViewModel();

            InitializeComponent();
        }
    }
}
