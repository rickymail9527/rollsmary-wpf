using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class ServiceCounterDtlView : BaseCore
    {
        public ServiceCounterDtlView()
        {
            this.DataContext = ViewModelLocator.ServiceCounterDtlViewMain(null);
            InitializeComponent();
        }

        public ServiceCounterDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ServiceCounterDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
