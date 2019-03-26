using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for BuyChipCurrMthView.xaml
    /// </summary>
    public partial class BuyChipCurrMthView : BaseCore {
        public BuyChipCurrMthView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.BuyChipCurrMth(null);
            InitializeComponent();
        }

        public BuyChipCurrMthView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.BuyChipCurrMth(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BuyChipCurrMth(null);
        }
    }
}
