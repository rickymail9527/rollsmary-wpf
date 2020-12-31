using RollsMary.Base.View;
namespace RollsMary.Accounting.View
{
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class SUNERPCefAgentDividendView : BaseCore
    {
        public SUNERPCefAgentDividendView()
        {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefAgentDividend(null);
            InitializeComponent();
        }

        public SUNERPCefAgentDividendView(string pKey = null)
        {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefAgentDividend(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            //Counter Rolling use single Instance
        }
    }
}