using RollsMary.Base.View;
using System.Windows;

namespace RollsMary.TeleBet.View {
    /// <summary>
    /// Interaction logic for SCMv3TelbApprovalDtlView.xaml
    /// </summary>
    public partial class SCMv3TelbApprovalDtlView : BaseCore {
        public SCMv3TelbApprovalDtlView() {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);
            InitializeComponent();
            ResetSize();
        }

        public SCMv3TelbApprovalDtlView(string pKey = null) {
            this.DataContext = TeleBet.ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(pKey);
            InitializeComponent();
            ResetSize();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SCMv3TelbApprovalDtl(null);

        }

        private void ResetSize() {
            double _heigh = (this.ActualHeight <= 400) ? SystemParameters.PrimaryScreenHeight - 400 : this.ActualHeight - 100;
            if (_heigh <= 400) {
                _heigh = 400;
            }
            dpTelebet.Height = _heigh / 2;
            dpEasyBet.Height = _heigh / 2;


        }

        private void BaseCore_SizeChanged(object sender, SizeChangedEventArgs e) {
            ResetSize();
        }
    }
}
