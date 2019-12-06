using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for AccountDataAnalysisView.xaml
    /// </summary>
    public partial class AccountDataAnalysisView : BaseCore {
        public AccountDataAnalysisView() {
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisView(null);
            InitializeComponent();
        }
        public AccountDataAnalysisView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AccountDataAnalysisView(null);
        }
    }
}
