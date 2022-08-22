using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統 > 權限管理 
    /// Interaction logic for RoleLst.xaml
    /// </summary>
    public partial class RoleLstView : BaseCore {
        public RoleLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleLst(null);
            InitializeComponent();
        }

        public RoleLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.RoleLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RoleLst(null);
        }
    }
}
