using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 客人管理
    /// Interaction logic for CustomerLst.xaml
    /// </summary>
    public partial class CustomerLstView : BaseCore {
        public CustomerLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerLst(null);
            InitializeComponent();
        }

        public CustomerLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerLst(null);
        }
    }
}
