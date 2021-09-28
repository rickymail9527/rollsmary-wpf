using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CustomerChipTranBLstView.xaml
    /// </summary>
    public partial class CustomerChipTranBLstView : BaseCore {
        public CustomerChipTranBLstView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerChipTranBLst(null);
            InitializeComponent();
        }

        public CustomerChipTranBLstView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CustomerChipTranBLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerChipTranBLst(null);
        }
    }
}
