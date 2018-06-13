namespace RollsMary.Base.View.UserControls {

    /// <summary>
    /// Interaction logic for UcAgentCode.xaml
    /// </summary>
    public partial class UcAgentView : BaseCore {

        public UcAgentView() {
            InitializeComponent();
        }

        public int LabelWidth {
            set {
                tbLabel.Width = value;
            }
        }
    }
}