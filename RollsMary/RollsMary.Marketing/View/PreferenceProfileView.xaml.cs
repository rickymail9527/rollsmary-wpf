
using RollsMary.Base.View;

namespace RollsMary.Marketing.View
{
    /// <summary>
    /// Interaction logic for MDAgentTypeApproveView.xaml
    /// </summary>
    public partial class PreferenceProfileView : BaseCore
    {
        public PreferenceProfileView()
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceProfileView(null);
            InitializeComponent();
        }

        public PreferenceProfileView(string pKey = null)
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceProfileView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceProfileView(null);
        }
    }
}
