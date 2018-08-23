using RollsMary.Base.ViewModel.UserControls;

namespace RollsMary.Base.View.UserControls {

    /// <summary>
    /// Interaction logic for UcAgentCode.xaml
    /// </summary>
    public partial class UcAgentViewV2 : BaseCore {

        public UcAgentViewV2() {
            // this.DataContext = ViewModel.ViewModelLocator.UcAgentViewV2(null);
            this.DataContext = new UcAgentViewV2Model();
            InitializeComponent();

        }

        //public UcAgentViewV2(string pKey = null) {
        //    this.DataContext = ViewModel.ViewModelLocator.UcAgentViewV2(pKey);
        //    InitializeComponent();
        //}

        //public override void ResetViewModel() {
        //    base.ResetViewModel();
        //    this.DataContext = ViewModel.ViewModelLocator.UcAgentViewV2(null);
        //}


        public int LabelWidth {
            set {
                tbLabel.Width = value;
            }
        }
    }
}