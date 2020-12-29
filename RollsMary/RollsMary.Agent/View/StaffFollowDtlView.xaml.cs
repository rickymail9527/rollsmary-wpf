using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class StaffFollowDtlView : BaseCore {
        public StaffFollowDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.StaffFollowDtl(null);
            InitializeComponent();
        }

        public StaffFollowDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.StaffFollowDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.StaffFollowDtl(null);
        }
    }
}
