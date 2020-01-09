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

namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupModifyBenefitsView.xaml
    /// </summary>
    public partial class PopupModifyBenefitsView : BaseCore {
        public PopupModifyBenefitsView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupModifyBenefits(null);
            InitializeComponent();
        }

        public PopupModifyBenefitsView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupModifyBenefits(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PopupModifyBenefits(null);
        }
    }
}
