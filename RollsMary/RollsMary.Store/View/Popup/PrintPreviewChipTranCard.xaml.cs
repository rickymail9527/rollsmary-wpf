using RollsMary.Base.View;

namespace RollsMary.Store.View.Popup {
    /// <summary>
    /// Interaction logic for PrintPreviewChipTranCard.xaml
    /// </summary>
    public partial class PrintPreviewChipTranCard : BaseCore {
        public PrintPreviewChipTranCard() {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTranCard(null);
            InitializeComponent();
        }

        public PrintPreviewChipTranCard(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.PrintPreviewChipTranCard(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintPreviewChipTranCard(null);
        }
    }
}
