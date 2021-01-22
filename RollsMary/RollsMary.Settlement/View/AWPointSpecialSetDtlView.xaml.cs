using RollsMary.Base.View;


namespace RollsMary.Settlement.View
{
    /// <summary>
    /// Interaction logic for AgentWynnPointSpecialSetDtlView.xaml
    /// </summary>
    public partial class AWPointSpecialSetDtlView : BaseCore
    {
        public AWPointSpecialSetDtlView()
        {
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetDtl(null);
            InitializeComponent();
        }

        public AWPointSpecialSetDtlView(string key = null)
        {
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetDtl(key);
            InitializeComponent();
        }


        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetDtl(null);
        }

    }
}
