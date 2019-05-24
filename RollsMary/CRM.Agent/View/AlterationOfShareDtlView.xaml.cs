using CRM.Agent.ViewModel;
using RollsMary.Base.View;

namespace CRM.Agent.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class AlterationOfShareDtlView : BaseCore
    {
        public AlterationOfShareDtlView() {
            this.DataContext = ViewModelLocator.AlterationOfShareDtlViewMain(null);
            InitializeComponent();
        }

        public AlterationOfShareDtlView(string pKey = null) {
            this.DataContext = ViewModelLocator.AlterationOfShareDtlViewMain(pKey);
            InitializeComponent();
        }

    }
}
