using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlAssessView.
    /// </summary>
    public partial class CreditControlAppointmentView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlAssessView class.
        /// </summary>
        public CreditControlAppointmentView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlAppointment(null);
            InitializeComponent();
        }

        public CreditControlAppointmentView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlAppointment(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlAppointment(null);
        }

    }
}