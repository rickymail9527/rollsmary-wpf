using RollsMary.Base.View;


namespace RollsMary.Store.View {
    /// <summary>
    /// Interaction logic for AgentProfileHoldChipTranLstView.xaml
    /// </summary>
    public partial class AgentProfileHoldChipTranLstView : BaseCore {
        public AgentProfileHoldChipTranLstView() {
            this.DataContext = ViewModel.ViewModelLocator.AgentProfileHoldChipTranLst(null);
            InitializeComponent();
        }

        public AgentProfileHoldChipTranLstView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.AgentProfileHoldChipTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentProfileHoldChipTranLst(null);
        }

    }
}
