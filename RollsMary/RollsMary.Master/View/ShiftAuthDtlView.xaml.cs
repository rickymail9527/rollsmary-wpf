using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統 > 權限管理 dtl
    /// Interaction logic for RoleDtl.xaml
    /// </summary>
    public partial class ShiftAuthDtlView : BaseCore {
        public ShiftAuthDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftAuthDtl(null);
            InitializeComponent();
        }

        public ShiftAuthDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftAuthDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftAuthDtl(null);
        }
    }
}
