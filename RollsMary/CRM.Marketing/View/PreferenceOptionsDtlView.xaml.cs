using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for PreferenceOptionsDtlView.xaml
    /// </summary>
    public partial class PreferenceOptionsDtlView : BaseCore {
        public PreferenceOptionsDtlView() {
            this.DataContext = ViewModelLocator.PreferenceOptionsDtlMain(null);
            InitializeComponent();
        }
        public PreferenceOptionsDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.PreferenceOptionsDtlMain(pKey);
            InitializeComponent();
        }
    }
}
