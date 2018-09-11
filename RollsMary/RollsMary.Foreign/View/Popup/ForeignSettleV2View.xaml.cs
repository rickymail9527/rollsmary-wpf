using RollsMary.Base.View;

namespace RollsMary.Foreign.View.Popup {
    /// <summary>
    /// Description for ForeignSettleView.
    /// </summary>
    public partial class ForeignSettleV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the ForeignSettleView class.
        /// </summary>
        public ForeignSettleV2View() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignSettleV2(null);
            InitializeComponent();
        }
        public ForeignSettleV2View(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignSettleV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignSettleV2(null);
        }
    }
}