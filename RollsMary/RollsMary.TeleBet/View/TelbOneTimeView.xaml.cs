using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelbOneTimeView.xaml
    /// </summary>
    public partial class TelbOneTimeView : BaseCore {
        public TelbOneTimeView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbOneTime(null);
            InitializeComponent();
        }

        public TelbOneTimeView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbOneTime(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.TelbOneTime(null);
        }
    }
}
