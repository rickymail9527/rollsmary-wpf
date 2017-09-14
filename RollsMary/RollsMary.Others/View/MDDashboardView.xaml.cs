using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for EventLstView.xaml
    /// </summary>
    public partial class MDDashboardView : BaseCore {
        public MDDashboardView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.MDDashboard(null);
            InitializeComponent();
        }

        public MDDashboardView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.MDDashboard(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MDDashboard(null);
        }
    }
}
