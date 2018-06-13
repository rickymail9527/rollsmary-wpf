using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for TelbApprovalDtlView.xaml
    /// </summary>
    public partial class TelbEmptyPageView : BaseCore {
        public TelbEmptyPageView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbEmptyPage(null);
            InitializeComponent();
        }

        public TelbEmptyPageView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.TelbEmptyPage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
