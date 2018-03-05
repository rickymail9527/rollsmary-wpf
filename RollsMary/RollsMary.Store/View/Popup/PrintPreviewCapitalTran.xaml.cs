using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewCapitalTran.xaml
    /// </summary>
    public partial class PrintPreviewCapitalTran : BaseCore {
        public PrintPreviewCapitalTran() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewCapitalTran(null);
            InitializeComponent();
        }

        public PrintPreviewCapitalTran(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewCapitalTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewCapitalTran(null);
        }
    }
}
