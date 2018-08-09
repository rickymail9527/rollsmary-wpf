using CRM.Marketing.ViewModel;
using RollsMary.Base.View;

namespace CRM.Marketing.View {
    /// <summary>
    /// Interaction logic for PreferenceOptions.xaml
    /// </summary>
    public partial class PreferenceOptionsLstView : BaseCore {
        public PreferenceOptionsLstView() {
            this.DataContext = ViewModelLocator.PreferenceOptionsLstMain(null);
            InitializeComponent();
        }
        public PreferenceOptionsLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.PreferenceOptionsLstMain(pKey);
            InitializeComponent();
        }
    }
}
