using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustomerChipTranBDtlView.xaml
    /// </summary>
    public partial class CustomerChipTranBDtlView : BaseCore {

        public CustomerChipTranBDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerChipTranBDtl(null);
            InitializeComponent();
        }

        public CustomerChipTranBDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerChipTranBDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerChipTranBDtl(null);
        }
    }
}
