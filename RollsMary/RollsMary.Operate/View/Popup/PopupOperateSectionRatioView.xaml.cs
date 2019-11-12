using RollsMary.Base.View;

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupOperateSectionRatioView.
    /// </summary>
    public partial class PopupOperateSectionRatioView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupOperateSectionRatioView class.
        /// </summary>
        public PopupOperateSectionRatioView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateSectionRatio(null);
            InitializeComponent();
        }

        public PopupOperateSectionRatioView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateSectionRatio(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateSectionRatio(null);
        }
    }
}