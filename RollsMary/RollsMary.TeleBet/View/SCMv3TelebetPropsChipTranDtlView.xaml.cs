using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetPropsChipTranDtlView.xaml
    /// </summary>
    public partial class SCMv3TelebetPropsChipTranDtlView : BaseCore {
        public SCMv3TelebetPropsChipTranDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranDtl(null);
            InitializeComponent();
        }
        public SCMv3TelebetPropsChipTranDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelebetPropsChipTranDtl(null);
        }
    }
}
