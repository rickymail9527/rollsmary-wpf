using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class CRMLookUpLstView : BaseCore
    {
        public CRMLookUpLstView()
        {
            this.DataContext = ViewModelLocator.CRMLookUpLstViewMain(null);
            InitializeComponent();
        }

        public CRMLookUpLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.CRMLookUpLstViewMain(pKey);
            InitializeComponent();
        }


    }


}
