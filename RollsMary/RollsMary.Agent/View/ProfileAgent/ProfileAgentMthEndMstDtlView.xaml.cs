using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentMthEndMstDtlView.xaml
    /// </summary>
    public partial class ProfileAgentMthEndMstDtlView : BaseCore {
        public ProfileAgentMthEndMstDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstDtl(null);
            InitializeComponent();
        }
        public ProfileAgentMthEndMstDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentMthEndMstLst(null);
        }
    }
}