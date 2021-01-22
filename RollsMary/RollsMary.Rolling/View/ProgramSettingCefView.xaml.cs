using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Page for Program Setting
    /// </summary>
    public partial class ProgramSettingCefView : BaseCore {
        public ProgramSettingCefView() {
            this.DataContext = ViewModel.ViewModelLocator.ProgramSettingCef(null);
            InitializeComponent();

        }

        public ProgramSettingCefView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.ProgramSettingCef(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            //Counter Rolling use single Instance
        }
    }
}
