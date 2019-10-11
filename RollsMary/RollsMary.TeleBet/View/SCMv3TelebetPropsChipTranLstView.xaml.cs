using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3ECityPropsChipLstView.xaml
    /// </summary>
    public partial class SCMv3TelebetPropsChipTranLstView : BaseCore {
        public SCMv3TelebetPropsChipTranLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranLst(null);
            InitializeComponent();
        }
        public SCMv3TelebetPropsChipTranLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranLst(null);
        }
    }
}
