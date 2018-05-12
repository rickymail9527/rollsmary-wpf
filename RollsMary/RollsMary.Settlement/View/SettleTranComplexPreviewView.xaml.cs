using RollsMary.Base.View;


namespace RollsMary.Settlement.View {
    /// <summary>
    /// Description for BPlayExchangeView.
    /// </summary>
    public partial class SettleTranComplexPreviewView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayExchangeView class.
        /// </summary>
        public SettleTranComplexPreviewView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexPreview(null);
            InitializeComponent();
        }
        public SettleTranComplexPreviewView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.SettleTranComplexPreview(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranComplexPreview(null);
        }

    }
}