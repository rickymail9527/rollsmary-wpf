using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SysTableLstView.xaml
    /// </summary>
    public partial class SpecialSMSWorkLstView : BaseCore {
        public SpecialSMSWorkLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSWorkLst(null);
            InitializeComponent();
        }
        public SpecialSMSWorkLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSWorkLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialSMSWorkLst(null);
        }
    }
}
