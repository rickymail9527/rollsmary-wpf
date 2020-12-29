namespace RollsMary.Base.View {

    /// <summary>
    /// Description for SearchPanel.
    /// </summary>
    public partial class SearchPanelConfigView : BaseCore {

        public SearchPanelConfigView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.SearchPanelConfig(null);
            InitializeComponent();
        }

        public SearchPanelConfigView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.SearchPanelConfig(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SearchPanelConfig(null);
        }
    }
}