using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class ExpenseTypeLstView : BaseCore
    {
        public ExpenseTypeLstView()
        {
            this.DataContext = ViewModelLocator.ExpenseTypeLstViewMain(null);
            InitializeComponent();
        }

        public ExpenseTypeLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ExpenseTypeLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
