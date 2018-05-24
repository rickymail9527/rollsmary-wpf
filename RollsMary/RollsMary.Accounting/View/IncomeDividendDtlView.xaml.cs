using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    public partial class IncomeDividendDtlView : BaseCore {
        public IncomeDividendDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendDtl(null);
            InitializeComponent();
        }

        public IncomeDividendDtlView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IncomeDividendDtl(null);
        }
    }
}
