using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranConvertView.
    /// </summary>
    public partial class ChipTranCurrExchangeView : BaseCore {

        public ChipTranCurrExchangeView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranCurrExchange(null);
            InitializeComponent();
        }

        public ChipTranCurrExchangeView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranCurrExchange(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranCurrExchange(null);
        }
    }
}