using RollsMary.Base.View;

namespace RollsMary.Settlement.View.Popup {
    /// <summary>
    /// Interaction logic for PopupListView.xaml
    /// </summary>
    public partial class PopupSettleListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupSettleListView() {
            this.DataContext = ViewModel.ViewModelLocator.PopupSettleList(null);
            InitializeComponent();
        }

        public PopupSettleListView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PopupSettleList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupSettleList(null);
        }
    }


}
