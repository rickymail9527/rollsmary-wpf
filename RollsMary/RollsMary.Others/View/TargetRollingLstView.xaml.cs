using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for DepartmentLstView.xaml
    /// </summary>
    public partial class TargetRollingLstView : BaseCore {
        public TargetRollingLstView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.TargetRollingLst(null);
            InitializeComponent();
        }

        public TargetRollingLstView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.TargetRollingLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TargetRollingLst(null);
        }
    }
}
