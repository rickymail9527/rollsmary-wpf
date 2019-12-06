using RollsMary.Base.View;

namespace RollsMary.BPlay.View.Popup {
    /// <summary>
    /// Description for BPlayRatioView.
    /// </summary>
    public partial class BPlayRatioView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayRatioView class.
        /// </summary>
        public BPlayRatioView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayRatio(null);
            InitializeComponent();
        }
        public BPlayRatioView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayRatio(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlayRatio(null);
        }
    }
}