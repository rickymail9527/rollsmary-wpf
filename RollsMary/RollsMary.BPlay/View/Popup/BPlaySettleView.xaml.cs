using RollsMary.Base.View;

namespace RollsMary.BPlay.View.Popup {
    /// <summary>
    /// Description for BPlaySettleView.
    /// </summary>
    public partial class BPlaySettleView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlaySettleView class.
        /// </summary>
        public BPlaySettleView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlaySettle(null);
            InitializeComponent();
        }
        public BPlaySettleView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlaySettle(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlaySettle(null);
        }
    }
}