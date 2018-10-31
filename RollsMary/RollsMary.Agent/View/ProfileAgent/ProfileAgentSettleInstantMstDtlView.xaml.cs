using RollsMary.Base.View;

namespace RollsMary.Agent.View.ProfileAgent {
    /// <summary>
    /// Interaction logic for ProfileAgentSettleInstantMstDtlView.xaml
    /// </summary>
    public partial class ProfileAgentSettleInstantMstDtlView : BaseCore {
        public ProfileAgentSettleInstantMstDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstDtl(null);
            InitializeComponent();
        }
        public ProfileAgentSettleInstantMstDtlView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ProfileAgentSettleInstantMstDtl(null);
        }
    }
}
