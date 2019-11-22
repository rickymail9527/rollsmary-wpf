using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.View.UserControls {
    /// <summary>
    /// Interaction logic for UcListV2View.xaml
    /// </summary>
    public partial class UcListV2View : BaseCore {
        public UcListV2View() {
            InitializeComponent();
        }

        private void Button_Click(object sender, RoutedEventArgs e) {
            Keyboard.Focus(UCItemList);
        }
    }
}
