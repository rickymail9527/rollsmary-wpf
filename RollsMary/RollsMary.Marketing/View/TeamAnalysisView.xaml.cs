using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for TeamAnalysisView.xaml
    /// </summary>
    public partial class TeamAnalysisView : BaseCore {
        public TeamAnalysisView() {
            this.DataContext = ViewModel.ViewModelLocator.TeamAnalysisView(null);
            InitializeComponent();
        }
        public TeamAnalysisView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.TeamAnalysisView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TeamAnalysisView(null);
        }
    }
}
