using RollsMary.Base.View;


namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperatingApprovalView.xaml
    /// </summary>
    public partial class FollowStaffView : BaseCore {
        public FollowStaffView() {
            this.DataContext = ViewModel.ViewModelLocator.FollowStaff(null);
            InitializeComponent();
        }

        public FollowStaffView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.FollowStaff(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.FollowStaff(null);
        }
    }
}
