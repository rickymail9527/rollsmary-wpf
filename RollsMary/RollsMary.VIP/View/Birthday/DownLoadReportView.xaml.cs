using RollsMary.VIP.ViewModel.Birthday;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    /// <summary>
    /// Interaction logic for GiftLstView.xaml
    /// </summary>
    public partial class DownLoadReportView : UserControl {
        public DownLoadReportView() {
            this.DataContext = new DownLoadReportViewModel();
            InitializeComponent();
        }
    }
}
