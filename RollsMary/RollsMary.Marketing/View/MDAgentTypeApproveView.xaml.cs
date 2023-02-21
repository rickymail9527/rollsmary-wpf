
using RollsMary.Base.View;

namespace RollsMary.Marketing.View
{
    /// <summary>
    /// Interaction logic for MDAgentTypeApproveView.xaml
    /// </summary>
    public partial class MDAgentTypeApproveView : BaseCore
    {
        public MDAgentTypeApproveView()
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentTypeApproveView(null);
            InitializeComponent();
        }

        public MDAgentTypeApproveView(string pKey = null)
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentTypeApproveView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentTypeApproveView(null);
        }
    }
}
