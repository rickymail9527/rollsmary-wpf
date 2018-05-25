using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MonthlyReportView.xaml
    /// </summary>
    public partial class MonthlyReportView : BaseCore {
        public MonthlyReportView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MonthlyReportView(null);
            InitializeComponent();
        }

        public MonthlyReportView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MonthlyReportView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MonthlyReportView(null);
        }
    }
}
