using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentPointSetMstDtlView.xaml
    /// </summary>
    public partial class ProfileAgentPointSetMstDtlView : BaseCore {
        public ProfileAgentPointSetMstDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstDtl(null);
            InitializeComponent();
        }

        public ProfileAgentPointSetMstDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentPointSetMstDtl(null);
        }
    }
}
