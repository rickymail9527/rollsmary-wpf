

using RollsMary.Base.View;

namespace RollsMary.Settlement.View
{
    /// <summary>
    /// Interaction logic for SettleTranAdditionalFeeSetLstView.xaml
    /// </summary>
    public partial class SettleTranAdditionalFeeSetLstView : BaseCore
    {
        public SettleTranAdditionalFeeSetLstView()
        {
            this.DataContext = ViewModel.ViewModelLocator.AWPointSpecialSetLst(null);
            InitializeComponent();
        }

        public SettleTranAdditionalFeeSetLstView(string key)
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
