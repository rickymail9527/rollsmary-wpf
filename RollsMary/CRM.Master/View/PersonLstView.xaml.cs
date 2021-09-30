using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class PersonLstView : BaseCore
    {
        public PersonLstView()
        {
            this.DataContext = ViewModelLocator.PersonLstViewMain(null);
            InitializeComponent();
        }

        public PersonLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.PersonLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
