using RollsMary.Base.View;
namespace RollsMary.CreditControl.View
{
    /// <summary>
    /// Interaction logic for Page1.xaml
    /// </summary>
    public partial class SUNERPCefCreditControlIOUExcludeView : BaseCore
    {
        public SUNERPCefCreditControlIOUExcludeView()
        {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditControlIOUExclude(null);
            InitializeComponent();
        }

        public SUNERPCefCreditControlIOUExcludeView(string pKey = null)
        {
            this.DataContext = ViewModel.ViewModelLocator.SUNERPCefCreditControlIOUExclude(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            //Counter Rolling use single Instance
        }
    }
}