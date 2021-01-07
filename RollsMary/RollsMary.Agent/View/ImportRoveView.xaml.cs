using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for ImportRoveView.xaml
    /// </summary>
    public partial class ImportRoveView : BaseCore  {
        public ImportRoveView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.ImportRove(null);
            InitializeComponent();
        }

        public ImportRoveView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.ImportRove(pKey);                      
            InitializeComponent();
        }
    }
}
