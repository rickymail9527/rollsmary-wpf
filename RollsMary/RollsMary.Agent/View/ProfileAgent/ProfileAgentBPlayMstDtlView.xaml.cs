using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentBPlayMstDtlView.xaml
    /// </summary>
    public partial class ProfileAgentBPlayMstDtlView : BaseCore {
        public ProfileAgentBPlayMstDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstDtl(null);
            InitializeComponent();
        }
        public ProfileAgentBPlayMstDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstDtl(null);
        }
    }
}
