using RollsMary.Base.View;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for MTBPointToAdmissionView.xaml
    /// </summary>
    public partial class MTBPointToAdmissionView : BaseCore {
        public MTBPointToAdmissionView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.MTBPointToAdmission(null);
            InitializeComponent();
        }

        public MTBPointToAdmissionView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.MTBPointToAdmission(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.MTBPointToAdmission(null);
        }

    }
}
