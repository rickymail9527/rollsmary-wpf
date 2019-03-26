using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統>用戶管理 dtl
    /// Interaction logic for UsrDtl.xaml
    /// </summary>
    public partial class UsrDtlView : BaseCore {
        public UsrDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.UsrDtl(null);
            InitializeComponent();
        }

        public UsrDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.UsrDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrDtl(null);
        }
    }
}
