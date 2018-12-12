using RollsMary.Base.View;

namespace RollsMary.Settlement.View {
    /// <summary>
    /// Interaction logic for IOUPenaltySetUpdView.xaml
    /// </summary>
    public partial class IOUPenaltySetUpdView : BaseCore {
        public IOUPenaltySetUpdView() {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetUpd(null);
            InitializeComponent();
        }

        public IOUPenaltySetUpdView(string pKey = null) {
            this.DataContext = Settlement.ViewModel.ViewModelLocator.IOUPenaltySetUpd(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.IOUPenaltySetUpd(null);
        }
    }
}
