using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// 營運管理 > 客人管理
    /// Interaction logic for CustomerDtl.xaml
    /// </summary>
    public partial class OperateCustomerDtlView : BaseCore {
        public OperateCustomerDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCustomerDtl(null);
            InitializeComponent();
        }

        public OperateCustomerDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCustomerDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCustomerDtl(null);
        }
    }
}
