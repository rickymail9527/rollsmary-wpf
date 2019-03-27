using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SysTableLstView.xaml
    /// </summary>
    public partial class SpecialSMSLstView : BaseCore {
        public SpecialSMSLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSLst(null);
            InitializeComponent();
        }
        public SpecialSMSLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialSMSLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialSMSLst(null);
        }
    }
}
