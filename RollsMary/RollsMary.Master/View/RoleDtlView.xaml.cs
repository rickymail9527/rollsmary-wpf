using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統 > 權限管理 dtl
    /// Interaction logic for RoleDtl.xaml
    /// </summary>
    public partial class RoleDtlView : BaseCore {
        public RoleDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleDtl(null);
            InitializeComponent();
        }

        public RoleDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleDtl(null);
        }
    }
}
