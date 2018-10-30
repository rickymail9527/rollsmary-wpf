using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentMthEndMstLstView.xaml
    /// </summary>
    public partial class ProfileAgentMthEndMstLstView : BaseCore {
        public ProfileAgentMthEndMstLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstLst(null);
            InitializeComponent();
        }
        public ProfileAgentMthEndMstLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstLst(null);
        }
    }
}
