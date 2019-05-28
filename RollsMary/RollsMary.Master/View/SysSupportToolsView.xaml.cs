using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SysSupportTools.xaml
    /// </summary>
    public partial class SysSupportToolsView : BaseCore {
        public SysSupportToolsView() {
            this.DataContext = ViewModel.ViewModelLocator.SysSupportTools(null);
            InitializeComponent();
        }

        public SysSupportToolsView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.SysSupportTools(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SysSupportTools(null);
        }
    }
}
