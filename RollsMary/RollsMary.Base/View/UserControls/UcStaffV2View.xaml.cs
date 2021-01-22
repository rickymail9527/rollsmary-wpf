namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcStaffView.xaml
    /// </summary>
    public partial class UcStaffV2View : BaseCore {
        public UcStaffV2View() {
            InitializeComponent();
        }
        public int LabelWidth {
            set {
                tbLabel.Width = value;
            }
        }
    }
}
