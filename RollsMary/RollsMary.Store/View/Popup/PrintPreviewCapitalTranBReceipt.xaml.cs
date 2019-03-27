using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewCapitalTranBReceipt.xaml
    /// </summary>
    public partial class PrintPreviewCapitalTranBReceipt : BaseCore {
        public PrintPreviewCapitalTranBReceipt() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewCapitalTranBReceipt(null);
            InitializeComponent();
        }

        public PrintPreviewCapitalTranBReceipt(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewCapitalTranBReceipt(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewCapitalTranBReceipt(null);
        }
    }
}
