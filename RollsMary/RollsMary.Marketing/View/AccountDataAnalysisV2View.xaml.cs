using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for AccountDataAnalysisView.xaml
    /// </summary>
    public partial class AccountDataAnalysisV2View : BaseCore {
        public AccountDataAnalysisV2View() {
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisV2View(null);
            InitializeComponent();
        }
        public AccountDataAnalysisV2View(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisV2View(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisV2View(null);
        }
    }
}
