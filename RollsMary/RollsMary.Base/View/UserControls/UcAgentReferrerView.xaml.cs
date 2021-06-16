namespace RollsMary.Base.View.UserControls {

    /// <summary>
    /// Interaction logic for UcAgentReferrerCode.xaml
    /// </summary>
    public partial class UcAgentReferrerView : BaseCore {

        public UcAgentReferrerView() {
            InitializeComponent();
        }

        public int LabelWidth {
            set {
                tbLabel.Width = value;
            }
        }
    }
}