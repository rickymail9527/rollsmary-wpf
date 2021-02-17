using RollsMary.Base.View;

namespace RollsMary.Others.View {

    /// <summary>
    /// Description for CurrencyRateLst.
    /// </summary>
    public partial class RemittanceCefView : BaseCore {

        public RemittanceCefView() {
            this.DataContext = ViewModel.ViewModelLocator.RemittanceCef(null);
            InitializeComponent();
        }

        public RemittanceCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.RemittanceCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceCef(null);
        }
    }
}