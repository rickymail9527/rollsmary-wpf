using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class EditableLookUpItemLstCefView : BaseCore {
        public EditableLookUpItemLstCefView() {
            this.DataContext = ViewModel.ViewModelLocator.EditableLookUpItemLstCefView(null);
            InitializeComponent();
        }
        public EditableLookUpItemLstCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.EditableLookUpItemLstCefView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EditableLookUpItemLstCefView(null);
        }
    }
}
