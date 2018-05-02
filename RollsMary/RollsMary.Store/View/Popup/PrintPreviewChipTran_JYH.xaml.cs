using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewChipTran_JYH.xaml
    /// </summary>
    public partial class PrintPreviewChipTran_JYH : BaseCore {
        public PrintPreviewChipTran_JYH() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTran_JYH(null);
            InitializeComponent();
        }

        public PrintPreviewChipTran_JYH(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTran_JYH(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewChipTran_JYH(null);
        }
    }
}
