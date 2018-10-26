using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class StaffFollowLstView : BaseCore {
        public StaffFollowLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.StaffFollowLst(null);
            InitializeComponent();
        }

        public StaffFollowLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.StaffFollowLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.StaffFollowLst(null);
        }
    }
}
