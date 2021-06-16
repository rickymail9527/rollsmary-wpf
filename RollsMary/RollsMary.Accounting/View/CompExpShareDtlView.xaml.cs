using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for CompExpShareDtlView.xaml
    /// </summary>
    public partial class CompExpShareDtlView : BaseCore {
        public CompExpShareDtlView() {
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareDtl(null);
            InitializeComponent();
        }

        public CompExpShareDtlView(string key) {
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareDtl(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareDtl(null);
        }
    }
}
