using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateLstView.xaml
    /// </summary>
    public partial class MiscLstView : BaseCore {
        public MiscLstView() {
            this.DataContext = ViewModel.ViewModelLocator.MiscLst(null);
            InitializeComponent();
        }

        public MiscLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.MiscLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MiscLst(null);
        }
    }
}
