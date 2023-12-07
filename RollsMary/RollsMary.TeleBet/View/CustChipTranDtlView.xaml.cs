using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustChipTranDtlView.xaml
    /// </summary>
    public partial class CustChipTranDtlView : BaseCore {
        public CustChipTranDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustChipTranDtl(null);
            InitializeComponent();
        }

        public CustChipTranDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustChipTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustChipTranDtl(null);
        }
    }
}
