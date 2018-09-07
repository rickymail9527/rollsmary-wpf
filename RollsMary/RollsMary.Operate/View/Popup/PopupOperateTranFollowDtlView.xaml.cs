namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupYTADtlView.xaml
    /// </summary>
    public partial class PopupOperateTranFollowDtlView : Base.View.BaseCore {
        /// <summary>
        /// Initializes a new instance of the PopupRouteLstView class.
        /// </summary>
        public PopupOperateTranFollowDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTranFollowDtl(null);
            InitializeComponent();
        }

        public PopupOperateTranFollowDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateTranFollowDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupOperateTranFollowDtl(null);
        }
    }
}
