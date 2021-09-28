using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for AuthorSourceView.xaml
    /// </summary>
    public partial class AuthorSourceView : BaseCore {
        public AuthorSourceView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.AuthorSource(null);
            InitializeComponent();
        }

        public AuthorSourceView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.AuthorSource(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AuthorSource(null);
        }
    }
}
