using RollsMary.Base.View;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for SettleInstantView.xaml
    /// </summary>
    public partial class SettleInstantView : BaseCore {
        public SettleInstantView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.SettleInstant(null);
            InitializeComponent();
        }

        public SettleInstantView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.SettleInstant(pKey);
            InitializeComponent();
        }
    }
}
