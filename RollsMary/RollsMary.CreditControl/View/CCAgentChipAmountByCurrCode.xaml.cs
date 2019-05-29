using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentCreditView.
    /// </summary>
    public partial class CCAgentChipAmountByCurrCodeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentCreditView class.
        /// </summary>
        public CCAgentChipAmountByCurrCodeView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentChipAmountByCurrCode(null);
            InitializeComponent();
        }

        public CCAgentChipAmountByCurrCodeView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentChipAmountByCurrCode(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentChipAmountByCurrCode(null);
        }
    }
}