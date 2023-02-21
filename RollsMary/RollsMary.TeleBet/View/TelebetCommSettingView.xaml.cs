using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelebetRequestAccountLstView.xaml
    /// </summary>
    public partial class TelebetCommSettingView : BaseCore {

        public TelebetCommSettingView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetCommSetting(null);
            InitializeComponent();
        }

        public TelebetCommSettingView(string pKey = null) {

            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelebetCommSetting(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelebetCommSetting(null);
        }
    }
}
