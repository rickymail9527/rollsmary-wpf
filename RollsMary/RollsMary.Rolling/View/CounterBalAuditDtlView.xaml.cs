using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for CounterBalAuditDtlView.xaml
    /// </summary>
    public partial class CounterBalAuditDtlView : BaseCore {
        public CounterBalAuditDtlView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalAuditDtl(null);
            InitializeComponent();
        }

        public CounterBalAuditDtlView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.CounterBalAuditDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CounterBalAuditDtl(null);
        }
    }
}
