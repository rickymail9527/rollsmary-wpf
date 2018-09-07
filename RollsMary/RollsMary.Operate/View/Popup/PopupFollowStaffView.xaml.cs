namespace RollsMary.Operate.View.Popup {
    public partial class PopupFollowStaffView : Base.View.BaseCore {
        public PopupFollowStaffView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupFollowStaff(null);
            InitializeComponent();
        }

        public PopupFollowStaffView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupFollowStaff(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupFollowStaff(null);
        }
    }
}
