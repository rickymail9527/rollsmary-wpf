using CRM.Master.ViewModel;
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

namespace CRM.Master.View {
    /// <summary>
    /// Interaction logic for WorkLogLstView.xaml
    /// </summary>
    public partial class WorkLogLstView : BaseCore {
        public WorkLogLstView() {
            this.DataContext = ViewModelLocator.WorkLogLstViewMain(null);
            InitializeComponent();
        }

        public WorkLogLstView(string pKey = null) {
            this.DataContext = ViewModelLocator.WorkLogLstViewMain(pKey);
            InitializeComponent();
        }
    }
}
