using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentAssetsRecordView.
    /// </summary>
    public partial class CCAgentAssetsRecordView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentAssetsRecordView class.
        /// </summary>

        public CCAgentAssetsRecordView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssetsRecord(null);
            InitializeComponent();
        }

        public CCAgentAssetsRecordView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssetsRecord(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentAssetsRecord(null);
        }
    }
}