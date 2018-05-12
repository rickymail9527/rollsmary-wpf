using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SysTableLstView.xaml
    /// </summary>
    public partial class SysSMSLstView : BaseCore {
        public SysSMSLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysSMSLst(null);
            InitializeComponent();
        }
        public SysSMSLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysSMSLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SysSMSLst(null);
        }
    }
}
