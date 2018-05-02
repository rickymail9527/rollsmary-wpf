namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PrintLayoutView.xaml
    /// </summary>
    public partial class PrintLayoutView : BaseCore {
        public PrintLayoutView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PrintLayout(null);
            InitializeComponent();
        }

        public PrintLayoutView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PrintLayout(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PrintLayout(null);
        }
    }
}
