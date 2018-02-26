using RollsMary.Base.View;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PreviewEnlargedImage.xaml
    /// </summary>
    public partial class PreviewEnlargedImageView : BaseCore {
        public PreviewEnlargedImageView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PreviewEnlargedImage(null);
            InitializeComponent();
        }

        public PreviewEnlargedImageView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.PreviewEnlargedImage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PreviewEnlargedImage(null);
        }
    }
}
