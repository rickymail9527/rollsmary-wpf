using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentStoreView.
    /// </summary>
    public partial class CCAgentStoreView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentStoreView class.
        /// </summary>
        public CCAgentStoreView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentStore(null);
            InitializeComponent();
        }

        public CCAgentStoreView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentStore(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentStore(null);
        }

    }
}