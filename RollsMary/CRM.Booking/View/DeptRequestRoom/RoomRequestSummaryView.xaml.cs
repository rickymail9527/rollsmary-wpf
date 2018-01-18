using System.Windows;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for SummaryListSummaryView.xaml
    /// </summary>
    public partial class RoomRequestSummaryView : UserControl {
        public RoomRequestSummaryView() {
            InitializeComponent();
        }

        public static readonly DependencyProperty IsSummaryListVisibleProperty = DependencyProperty.Register("IsSummaryListVisible", typeof(bool), typeof(RoomRequestSummaryView), new FrameworkPropertyMetadata(true) { BindsTwoWayByDefault = true });
        public bool IsSummaryListVisible {
            get { return (bool)this.GetValue(IsSummaryListVisibleProperty); }
            set { this.SetValue(IsSummaryListVisibleProperty, value); }
        }
    }
}
