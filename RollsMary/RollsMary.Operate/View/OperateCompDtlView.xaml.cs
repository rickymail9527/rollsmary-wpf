using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateCompDtlView.xaml
    /// </summary>
    public partial class OperateCompDtlView : BaseCore {
        public OperateCompDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompDtl(null);
            InitializeComponent();
        }
        public OperateCompDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCompDtl(null);
        }
    }
}
