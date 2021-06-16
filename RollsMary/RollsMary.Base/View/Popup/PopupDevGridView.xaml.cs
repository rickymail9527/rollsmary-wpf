namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupDevGridView.
    /// </summary>
    public partial class PopupDevGridView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupDevGridView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDevGrid(null);
            InitializeComponent();
        }

        public PopupDevGridView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupDevGrid(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupDevGrid(null);
        }
    }
}