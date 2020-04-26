using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateCompShareDtlView.xaml
    /// </summary>
    public partial class OperateCompShareDtlView : BaseCore {
        public OperateCompShareDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompShareDtl(null);
            InitializeComponent();
        }

        public OperateCompShareDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateCompShareDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateCompShareDtl(null);
        }
    }
}
