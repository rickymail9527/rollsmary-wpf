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

namespace RollsMary.Operate.View.Popup {
    /// <summary>
    /// Interaction logic for PopupOperateCompCreditDtlView.xaml
    /// </summary>
    public partial class PopupOperateCompCreditDtlView : BaseCore {
        public PopupOperateCompCreditDtlView() {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateCompCreditDtl(null);
            InitializeComponent();
        }

        public PopupOperateCompCreditDtlView(string pKey = null) {
            this.DataContext = Operate.ViewModel.ViewModelLocator.PopupOperateCompCreditDtl(pKey);
            InitializeComponent();
        }
    }
}
