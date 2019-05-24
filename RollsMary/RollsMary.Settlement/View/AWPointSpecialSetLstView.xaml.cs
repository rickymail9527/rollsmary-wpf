

using RollsMary.Base.View;

namespace RollsMary.Settlement.View
{
    /// <summary>
    /// Interaction logic for AgentWynnPointSpecialSetLstView.xaml
    /// </summary>
    public partial class AWPointSpecialSetLstView : BaseCore
    {
        public AWPointSpecialSetLstView()
        {
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetLst(null);
            InitializeComponent();
        }

        public AWPointSpecialSetLstView(string key)
        {
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetLst(key);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetLst(null);
        }
    }
}
