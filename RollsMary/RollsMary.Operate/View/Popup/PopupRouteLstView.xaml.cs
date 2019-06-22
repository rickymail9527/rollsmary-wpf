namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Description for PopupRouteLstView.
    /// </summary>
    public partial class PopupRouteLstView : Base.View.BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupRouteLstView class.
        /// </summary>
        public PopupRouteLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupRouteLst(null);
            InitializeComponent();
        }

        public PopupRouteLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupRouteLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupRouteLst(null);
        }
    }
}