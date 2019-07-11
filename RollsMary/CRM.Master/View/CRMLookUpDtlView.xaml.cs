using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class CRMLookUpDtlView : BaseCore
    {
        public CRMLookUpDtlView()
        {
            this.DataContext = ViewModelLocator.CRMLookUpDtlViewMain(null);
            InitializeComponent();
        }

        public CRMLookUpDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.CRMLookUpDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
