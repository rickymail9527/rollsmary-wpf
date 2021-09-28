using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewChipTran.xaml
    /// </summary>
    public partial class PrintPreviewChipTran : BaseCore {
        public PrintPreviewChipTran() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTran(null);
            InitializeComponent();
        }

        public PrintPreviewChipTran(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTran(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewChipTran(null);
        }
    }
}
