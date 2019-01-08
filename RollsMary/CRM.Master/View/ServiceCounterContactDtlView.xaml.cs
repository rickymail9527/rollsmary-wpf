using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class ServiceCounterContactDtlView : BaseCore
    {
        public ServiceCounterContactDtlView()
        {
            this.DataContext = ViewModelLocator.ServiceCounterContactDtlViewMain(null);
            InitializeComponent();
        }

        public ServiceCounterContactDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ServiceCounterContactDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
