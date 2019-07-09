using RollsMary.Base.View;

namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for DepartmentDtlView.xaml
    /// </summary>
    public partial class TargetRollingDtlView : BaseCore {
        public TargetRollingDtlView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.TargetRollingDtl(null);
            InitializeComponent();
        }

        public TargetRollingDtlView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.TargetRollingDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TargetRollingDtl(null);
        }
    }
}
