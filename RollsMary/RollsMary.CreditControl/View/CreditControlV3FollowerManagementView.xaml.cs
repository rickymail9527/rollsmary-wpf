using RollsMary.Base.View;


namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Interaction logic for CreditAgentFollowerView.xaml
    /// </summary>
    public partial class CreditControlV3FollowerManagementView : BaseCore {
        public CreditControlV3FollowerManagementView() {
            this.DataContext = ViewModel.ViewModelLocator.CreditControlV3FollowerManagement(null);
            InitializeComponent();
        }

        public CreditControlV3FollowerManagementView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.CreditControlV3FollowerManagement(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlV3FollowerManagement(null);
        }
    }
}
