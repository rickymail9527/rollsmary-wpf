using RollsMary.Base.View;


namespace RollsMary.Place.View {
    /// <summary>
    /// Interaction logic for OperatingApprovalView.xaml
    /// </summary>
    public partial class MDContactNotesView : BaseCore {
        public MDContactNotesView() {
            this.DataContext = ViewModel.ViewModelLocator.MDContactNotes(null);
            InitializeComponent();
        }

        public MDContactNotesView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.MDContactNotes(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.MDContactNotes(null);
        }
    }
}
