namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupDevTreeListView.
    /// </summary>
    public partial class PopupDevTreeListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupDevTreeListView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDevTreeList(null);
            InitializeComponent();
        }

        public PopupDevTreeListView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDevTreeList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupDevTreeList(null);
        }
    }
}