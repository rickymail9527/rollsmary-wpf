using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for RoleActionItemView.xaml
    /// </summary>
    public partial class RoleActionItemView : BaseCore {
        public RoleActionItemView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleActionItem(null);
            InitializeComponent();
        }

        public RoleActionItemView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleActionItem(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleActionItem(null);
        }
    }
}
