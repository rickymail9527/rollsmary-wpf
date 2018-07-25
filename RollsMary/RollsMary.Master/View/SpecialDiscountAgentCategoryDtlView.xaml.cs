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

namespace RollsMary.Master.View {
    /// <summary>
    /// Interaction logic for SpecialDiscountAgentCategoryDtlView.xaml
    /// </summary>
    public partial class SpecialDiscountAgentCategoryDtlView : BaseCore {
        public SpecialDiscountAgentCategoryDtlView() {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialDiscountAgentCategoryDtl(null);
            InitializeComponent();
        }
        public SpecialDiscountAgentCategoryDtlView(string pKey = null) {
            this.DataContext = Master.ViewModel.ViewModelLocator.SpecialDiscountAgentCategoryDtl(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.SpecialDiscountAgentCategoryDtl(null);
        }
    }
}
