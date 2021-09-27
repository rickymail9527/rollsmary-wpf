using RollsMary.Base.View;

namespace RollsMary.Marketing.View {


    public partial class PreferenceChangeLogView : BaseCore {
        public PreferenceChangeLogView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceChangeLogView(null);
            InitializeComponent();
        }

        public PreferenceChangeLogView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceChangeLogView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.PreferenceChangeLogView(null);
        }
    }
}
