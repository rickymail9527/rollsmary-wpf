using RollsMary.VIP.ViewModel.Birthday;
using System.Windows.Controls;

namespace RollsMary.VIP.View.Birthday {
    /// <summary>
    /// Interaction logic for GiftDtlView.xaml
    /// </summary>
    public partial class GiftImgView : UserControl {
        public GiftImgView(BirthdayGiftDtlViewModel dataContext) {
            this.DataContext = dataContext;

            InitializeComponent();
        }
    }
}
