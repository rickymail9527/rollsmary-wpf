using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranDiscountChipExchangeView.
    /// </summary>
    public partial class ChipTranDiscountChipExchangeView : BaseCore {

        public ChipTranDiscountChipExchangeView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranDiscountChipExchange(null);
            InitializeComponent();
        }

        public ChipTranDiscountChipExchangeView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranDiscountChipExchange(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranDiscountChipExchange(null);
        }
    }
}