using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class PersonDtlView : BaseCore
    {
        public PersonDtlView()
        {
            this.DataContext = ViewModelLocator.PersonDtlViewMain(null);
            InitializeComponent();
        }

        public PersonDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.PersonDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
