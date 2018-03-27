using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統 > 權限管理 dtl
    /// Interaction logic for RoleDtl.xaml
    /// </summary>
    public partial class ShiftUserDtlView : BaseCore {
        public ShiftUserDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftUserDtl(null);
            InitializeComponent();
        }

        public ShiftUserDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.ShiftUserDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ShiftUserDtl(null);
        }
    }
}
