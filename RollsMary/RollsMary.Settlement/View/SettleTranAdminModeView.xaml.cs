using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for SettleTranAdminModeView.xaml
    /// </summary>
    public partial class SettleTranAdminModeView : BaseCore {
        public SettleTranAdminModeView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranAdminMode(null);
            InitializeComponent();
        }

        public SettleTranAdminModeView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranAdminMode(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranAdminMode(null);
        }
    }
}
