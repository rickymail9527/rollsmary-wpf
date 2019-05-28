namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupMDLeaveFollowReminderView.xaml
    /// </summary>
    public partial class PopupMDLeaveFollowReminderView : BaseCore {
        public PopupMDLeaveFollowReminderView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMDLeaveFollowReminderView(null);
            InitializeComponent();
        }

        public PopupMDLeaveFollowReminderView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupMDLeaveFollowReminderView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupMDLeaveFollowReminderView(null);
        }
    }
}
