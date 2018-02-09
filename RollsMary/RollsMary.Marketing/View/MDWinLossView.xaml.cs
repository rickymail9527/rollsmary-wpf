using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDWinLossView.xaml
    /// </summary>
    public partial class MDWinLossView : BaseCore {
        public MDWinLossView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDWinLossView(null);
            InitializeComponent();
        }
        public MDWinLossView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDWinLossView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MDWinLossView(null);
        }
    }
}
