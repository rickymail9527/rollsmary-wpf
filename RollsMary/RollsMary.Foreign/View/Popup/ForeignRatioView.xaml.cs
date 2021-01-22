using RollsMary.Base.View;

namespace RollsMary.Foreign.View.Popup {
    /// <summary>
    /// Description for ForeignRatioView.
    /// </summary>
    public partial class ForeignRatioView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayRatioView class.
        /// </summary>
        public ForeignRatioView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignRatio(null);
            InitializeComponent();
        }
        public ForeignRatioView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignRatio(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignRatio(null);
        }

    }
}