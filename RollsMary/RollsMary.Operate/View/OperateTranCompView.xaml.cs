using RollsMary.Base.View;
using System.Windows;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateTranCompView.xaml
    /// </summary>
    public partial class OperateTranCompView : BaseCore {
        public OperateTranCompView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranComp(null);
            InitializeComponent();
        }

        public OperateTranCompView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateTranComp(pKey);
            InitializeComponent();
        }
    }
}
