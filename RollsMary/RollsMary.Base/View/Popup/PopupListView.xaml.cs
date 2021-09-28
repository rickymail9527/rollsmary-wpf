namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupListView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupList(null);
            InitializeComponent();
        }

        public PopupListView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupList(null);
        }
    }
}