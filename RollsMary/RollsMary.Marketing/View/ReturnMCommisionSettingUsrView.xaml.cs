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

namespace RollsMary.Marketing.View
{
    /// <summary>
    /// Interaction logic for ReturnMCommisionSettingUsrView.xaml
    /// </summary>
    public partial class ReturnMCommisionSettingUsrView : BaseCore
    {
          public ReturnMCommisionSettingUsrView()
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.ReturnMCommisionSettingUsrView(null);
            InitializeComponent();
        }

        public ReturnMCommisionSettingUsrView(string pKey = null)
        {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.ReturnMCommisionSettingUsrView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel()
        {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.ReturnMCommisionSettingUsrView(null);
        }

    }
}
