using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateCompLstView.xaml
    /// </summary>
    public partial class OperateCompLstView : BaseCore {
        public OperateCompLstView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompLst(null);
            InitializeComponent();
        }

        public OperateCompLstView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCompLst(null);
        }
    }
}
