using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// 系統>用戶管理 
    /// Interaction logic for UserLst.xaml
    /// </summary>
    public partial class UsrLstView : BaseCore {
        public UsrLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.UsrLst(null);
            InitializeComponent();
        }

        public UsrLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.UsrLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrLst(null);
        }
    }
}
