
using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranConvertView.
    /// </summary>
    public partial class ChipTranMTBChipExchangeView : BaseCore {

        public ChipTranMTBChipExchangeView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranMTBChipExchange(null);
            InitializeComponent();
        }

        public ChipTranMTBChipExchangeView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranMTBChipExchange(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranMTBChipExchange(null);
        }
    }
}
