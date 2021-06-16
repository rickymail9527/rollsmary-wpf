using RollsMary.Base.View;
namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateLocationGrpLstView.xaml
    /// </summary>
    public partial class OperateLocationGrpLstView : BaseCore {
        public OperateLocationGrpLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateLocationGrpLst(null);
            InitializeComponent();
        }

        public OperateLocationGrpLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateLocationGrpLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateLocationGrpLst(null);
        }
    }
}
