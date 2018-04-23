using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    public partial class IncomeDividendLstView : BaseCore {
        public IncomeDividendLstView() {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendLst(null);
            InitializeComponent();
        }

        public IncomeDividendLstView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendLst(null);
        }
    }
}
