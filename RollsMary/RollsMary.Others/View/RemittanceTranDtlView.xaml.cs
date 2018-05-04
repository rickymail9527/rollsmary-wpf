using RollsMary.Base.View;


namespace RollsMary.Others.View {
    /// <summary>
    /// Interaction logic for RemittanceTranDtlView.xaml
    /// </summary>
    public partial class RemittanceTranDtlView : BaseCore {
        public RemittanceTranDtlView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranDtl(null);
            InitializeComponent();
        }

        public RemittanceTranDtlView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceTranDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceTranDtl(null);
        }
    }
}
