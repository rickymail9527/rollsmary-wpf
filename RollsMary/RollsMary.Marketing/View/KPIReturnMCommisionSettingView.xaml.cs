using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for KPIReturnMCommisionSettingView.xaml
    /// </summary>

    public partial class KPIReturnMCommisionSettingView : BaseCore {
        public KPIReturnMCommisionSettingView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPIReturnMCommisionSettingView(null);
            InitializeComponent();
        }

        public KPIReturnMCommisionSettingView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPIReturnMCommisionSettingView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.KPIReturnMCommisionSettingView(null);
        }

    }
}
