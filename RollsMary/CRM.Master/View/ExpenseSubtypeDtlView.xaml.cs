using CRM.Master.ViewModel;
using RollsMary.Base.View;

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for MainWindow.xaml
    /// </summary>
    public partial class ExpenseSubtypeDtlView : BaseCore
    {
        public ExpenseSubtypeDtlView()
        {
            this.DataContext = ViewModelLocator.ExpenseSubtypeDtlViewMain(null);
            InitializeComponent();
        }

        public ExpenseSubtypeDtlView(string pKey = null)
        {
            this.DataContext = ViewModelLocator.ExpenseSubtypeDtlViewMain(pKey);
            InitializeComponent();
        }


    }



}
