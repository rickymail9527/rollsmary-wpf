using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// 運營管理 > 客人管理
    /// Interaction logic for CustomerLst.xaml
    /// </summary>
    public partial class OperateCustomerLstView : BaseCore {
        public OperateCustomerLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCustomerLst(null);
            InitializeComponent();
        }

        public OperateCustomerLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCustomerLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCustomerLst(null);
        }
    }
}
