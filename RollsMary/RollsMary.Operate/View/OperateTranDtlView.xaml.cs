using RollsMary.Base.View;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateTranDtlView.xaml
    /// </summary>
    public partial class OperateTranDtlView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the OperateTranDtlView class.
        /// </summary>
        public OperateTranDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranDtl(null);
            InitializeComponent();
        }

        public OperateTranDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateTranDtl(null);
        }
    }
}
