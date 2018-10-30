namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class PopupTeamMemberListView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the PopupActionBy class.
        /// </summary>
        public PopupTeamMemberListView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTeamMemberList(null);
            InitializeComponent();
        }

        public PopupTeamMemberListView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupTeamMemberList(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupTeamMemberList(null);
        }
    }
}