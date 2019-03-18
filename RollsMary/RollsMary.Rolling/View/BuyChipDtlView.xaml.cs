using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for BuyChipDtlView.xaml
    /// </summary>
    public partial class BuyChipDtlView : BaseCore {
        public BuyChipDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.BuyChipDtl(null);
            InitializeComponent();
        }

        public BuyChipDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.BuyChipDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BuyChipDtl(null);
        }
    }
}
