using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentSettleInstantMstLstView.xaml
    /// </summary>
    public partial class ProfileAgentSettleInstantMstLstView :  BaseCore {
        public ProfileAgentSettleInstantMstLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstLst(null);
            InitializeComponent();
        }

        public ProfileAgentSettleInstantMstLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstLst(null);
        }

    }
}
