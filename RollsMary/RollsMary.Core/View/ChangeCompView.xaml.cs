using RollsMary.Base.View;
using RollsMary.Core.ViewModel;

namespace RollsMary.Core.View {

    /// <summary>
    /// Interaction logic for ChangeCompView.xaml
    /// </summary>
    public partial class ChangeCompView : BaseCore {

        public ChangeCompView() {
            InitializeComponent();
            this.DataContext = ViewModelLocator.ChangeComp;
        }
    }
}