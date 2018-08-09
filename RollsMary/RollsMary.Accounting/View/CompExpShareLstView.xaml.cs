using RollsMary.Base.View;

namespace RollsMary.Accounting.View {
    /// <summary>
    /// Interaction logic for CompExpShareLstView.xaml
    /// </summary>
    public partial class CompExpShareLstView : BaseCore {
        public CompExpShareLstView() {
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareLst(null);
            InitializeComponent();
        }

        public CompExpShareLstView(string key = null) {
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CompExpShareLst(null);
        }
    }
}
