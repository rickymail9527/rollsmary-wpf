using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupListView.xaml
    /// </summary>
    public partial class PopupMarkerCalculatorView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupMarkerCalculatorView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupMarkerCalculator(null);
            InitializeComponent();
        }

        public PopupMarkerCalculatorView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupMarkerCalculator(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMarkerCalculator(null);
        }
    }


}

