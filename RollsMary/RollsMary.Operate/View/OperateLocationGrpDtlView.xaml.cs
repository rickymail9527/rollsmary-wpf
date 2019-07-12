using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateLocationGrpDtlView.xaml
    /// </summary>
    public partial class OperateLocationGrpDtlView : BaseCore {
        public OperateLocationGrpDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateLocationGrpDtl(null);
            InitializeComponent();
        }
        public OperateLocationGrpDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateLocationGrpDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateLocationGrpDtl(null);
        }
    }
}
