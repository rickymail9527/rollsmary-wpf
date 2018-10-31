using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentPointSetMstLstView.xaml
    /// </summary>
    public partial class ProfileAgentPointSetMstLstView : BaseCore {
        public ProfileAgentPointSetMstLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstLst(null);
            InitializeComponent();
        }

        public ProfileAgentPointSetMstLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstLst(null);
        }
    }
}
