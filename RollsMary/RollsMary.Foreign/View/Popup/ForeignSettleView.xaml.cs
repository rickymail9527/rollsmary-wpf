using RollsMary.Base.View;

namespace RollsMary.Foreign.View.Popup {
    /// <summary>
    /// Description for ForeignSettleView.
    /// </summary>
    public partial class ForeignSettleView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the ForeignSettleView class.
        /// </summary>
        public ForeignSettleView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignSettle(null);
            InitializeComponent();
        }
        public ForeignSettleView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignSettle(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignSettle(null);
        }
    }
}