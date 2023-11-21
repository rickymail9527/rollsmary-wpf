using RollsMary.Base.View;

namespace RollsMary.Master.View {
    /// <summary>
    /// Description for ExcludeUserLst.
    /// </summary>
    public partial class ExcludeUserLstView : BaseCore {

        public ExcludeUserLstView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.ExcludeUserLst(null);
            InitializeComponent();
        }

        public ExcludeUserLstView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.ExcludeUserLst(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ExcludeUserLst(null);
        }
    }
}