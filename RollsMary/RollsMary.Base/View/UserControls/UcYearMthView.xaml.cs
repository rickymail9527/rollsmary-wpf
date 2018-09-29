namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcYearMth.xaml
    /// </summary>
    public partial class UcYearMthView : BaseCore {
        public UcYearMthView() {
            InitializeComponent();
        }
        public int LabelWidth {
            set {
                tbYearMth.Width = value;
            }
        }
    }
}
