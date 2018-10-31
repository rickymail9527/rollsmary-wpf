using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentBPlayMstLstView.xaml
    /// </summary>
    public partial class ProfileAgentBPlayMstLstView : BaseCore {
        public ProfileAgentBPlayMstLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstLst(null);
            InitializeComponent();
        }
        public ProfileAgentBPlayMstLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentBPlayMstLst(null);
        }
    }
}