using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateGameSiteDtlView.xaml
    /// </summary>
    public partial class OperateGameSiteDtlView : BaseCore {
        public OperateGameSiteDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateGameSiteDtl(null);
            InitializeComponent();
        }
        public OperateGameSiteDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateGameSiteDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateGameSiteDtl(null);
        }
    }
}
