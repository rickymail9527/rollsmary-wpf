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
using System.Windows.Shapes;

namespace RollsMary.Operate.View {
    /// <summary>
    /// Interaction logic for OperateMasterFollowShiftDtlView.xaml
    /// </summary>
    public partial class OperateMasterFollowShiftDtlView : BaseCore {
        public OperateMasterFollowShiftDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateMasterFollowShiftDtl(null);
            InitializeComponent();
        }

        public OperateMasterFollowShiftDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.OperateMasterFollowShiftDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.OperateMasterFollowShiftDtl(null);
        }
    }
}

