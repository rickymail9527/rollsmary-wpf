using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>

    public partial class ExpenseSubTypeLstView : BaseCore
    {
        public ExpenseSubTypeLstView()
        {
            this.DataContext = ViewModelLocator.ExpenseSubTypeLstViewMain(null);
            InitializeComponent();
        }

        public ExpenseSubTypeLstView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ExpenseSubTypeLstViewMain(pKey);
            InitializeComponent();
        }


    }
}
