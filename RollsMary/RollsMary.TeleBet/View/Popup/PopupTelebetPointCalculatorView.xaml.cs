using RollsMary.Base.View;

namespace RollsMary.TeleBet.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupTelebetPointCalculatorView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupRollingConfirm class.
        /// </summary>
        public PopupTelebetPointCalculatorView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetPointCalculator(null);
            InitializeComponent();
        }

        public PopupTelebetPointCalculatorView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetPointCalculator(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTelebetPointCalculator(null);
        }

    }
}
