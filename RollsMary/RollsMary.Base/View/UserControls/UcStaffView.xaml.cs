namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcStaffView.xaml
    /// </summary>
    public partial class UcStaffView : BaseCore {
        public UcStaffView() {
            InitializeComponent();
        }
        public int LabelWidth {
            set {
                tbLabel.Width = value;
            }
        }
    }
}
