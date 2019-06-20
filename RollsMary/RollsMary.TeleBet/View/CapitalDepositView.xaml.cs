using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for CapitalDeposit.xaml
    /// </summary>
    public partial class CapitalDepositView : BaseCore {
        public CapitalDepositView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CapitalDeposit(null);
            InitializeComponent();
        }

        public CapitalDepositView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.CapitalDeposit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalDeposit(null);
        }
    }
}
