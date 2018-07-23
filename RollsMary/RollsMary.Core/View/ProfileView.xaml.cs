using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    /// <summary>
    /// Interaction logic for EditUserInfoView.xaml
    /// </summary>
    public partial class ProfileView : BaseCore {

        public ProfileView() {
            InitializeComponent();
            DataContext = ViewModelLocator.Profile;
        }
    }
}