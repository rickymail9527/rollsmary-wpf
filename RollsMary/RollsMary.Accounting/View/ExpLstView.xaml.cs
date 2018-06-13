using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for FxRateLstView.xaml
    /// </summary>
    public partial class ExpLstView : BaseCore {
        public ExpLstView() {
            this.DataContext = ViewModel.ViewModelLocator.ExpLst(null);
            InitializeComponent();
        }

        public ExpLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.ExpLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExpLst(null);
        }
    }
}
