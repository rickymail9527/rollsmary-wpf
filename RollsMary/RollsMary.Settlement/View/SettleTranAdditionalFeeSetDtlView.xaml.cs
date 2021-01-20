using RollsMary.Base.View;


namespace RollsMary.Settlement.View
{
    /// <summary>
    /// Interaction logic for SettleTranAdditionalFeeSetDtlView.xaml
    /// </summary>
    public partial class SettleTranAdditionalFeeSetDtlView : BaseCore
    {
        public SettleTranAdditionalFeeSetDtlView()
        {
            this.DataContext = ViewModel.ViewModelLocator.SettleTranAdditionalFeeSetDtl(null);
            InitializeComponent();
        }

        public SettleTranAdditionalFeeSetDtlView(string key = null)
        {
            this.DataContext = ViewModel.ViewModelLocator.SettleTranAdditionalFeeSetDtl(key);
            InitializeComponent();
        }


        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SettleTranAdditionalFeeSetDtl(null);
        }

    }
}
