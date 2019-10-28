using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class ExpenseTypeDtlView : BaseCore
    {
        public ExpenseTypeDtlView()
        {
            this.DataContext = ViewModelLocator.ExpenseTypeDtlViewMain(null);
            InitializeComponent();
        }

        public ExpenseTypeDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ExpenseTypeDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
