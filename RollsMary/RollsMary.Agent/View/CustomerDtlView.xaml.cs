using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 戶口資料 > 客人管理
    /// Interaction logic for CustomerDtl.xaml
    /// </summary>
    public partial class CustomerDtlView : BaseCore {
        public CustomerDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerDtl(null);
            InitializeComponent();
        }

        public CustomerDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.CustomerDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CustomerDtl(null);
        }
    }
}
