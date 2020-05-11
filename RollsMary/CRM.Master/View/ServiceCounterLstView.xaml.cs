using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class ServiceCounterLstView : BaseCore
    {
        public ServiceCounterLstView()
        {
            this.DataContext = ViewModelLocator.ServiceCounterLstViewMain(null);
            InitializeComponent();
        }

        public ServiceCounterLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ServiceCounterLstViewMain(pKey);
            InitializeComponent();
        }

        private void lvServiceCounter_MouseDoubleClick(object sender, System.Windows.Input.MouseButtonEventArgs e)
        {

        }


    }


}
