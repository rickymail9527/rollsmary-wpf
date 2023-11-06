using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for EditableLookUpItemLst.
    /// </summary>
    public partial class EditableLookUpItemLstView : BaseCore {

        public EditableLookUpItemLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.EditableLookUpItemLst(null);
            InitializeComponent();
        }

        public EditableLookUpItemLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.EditableLookUpItemLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.EditableLookUpItemLst(null);
        }
    }
}