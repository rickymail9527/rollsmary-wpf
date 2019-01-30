using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewChipTranReceipt.xaml
    /// </summary>
    public partial class PrintPreviewChipTranReceipt : BaseCore {
        public PrintPreviewChipTranReceipt() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTranReceipt(null);
            InitializeComponent();
        }

        public PrintPreviewChipTranReceipt(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTranReceipt(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewChipTranReceipt(null);
        }
    }
}
