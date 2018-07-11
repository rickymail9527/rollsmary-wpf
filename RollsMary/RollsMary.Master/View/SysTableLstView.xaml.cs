using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SysTableLstView.xaml
    /// </summary>
    public partial class SysTableLstView : BaseCore {
        public SysTableLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysTableLst(null);
            InitializeComponent();
        }
        public SysTableLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SysTableLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SysTableLst(null);
        }
    }
}
