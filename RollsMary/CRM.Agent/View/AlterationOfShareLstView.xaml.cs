using CRM.Agent.ViewModel;
using RollsMary.Base.View;

namespace CRM.Agent.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class AlterationOfShareLstView : BaseCore
    {
        public AlterationOfShareLstView() {
            this.DataContext = ViewModelLocator.AlterationOfShareLstViewMain(null);
            InitializeComponent();
        }

        public AlterationOfShareLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.AlterationOfShareLstViewMain(pKey);
            InitializeComponent();
        }

    }
}
