using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetPropsChipTranDtlView.xaml
    /// </summary>
    public partial class PropsChipTranDtlView : BaseCore {
        public PropsChipTranDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.PropsChipTranDtl(null);
            InitializeComponent();
        }
        public PropsChipTranDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.PropsChipTranDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PropsChipTranDtl(null);
        }
    }
}
