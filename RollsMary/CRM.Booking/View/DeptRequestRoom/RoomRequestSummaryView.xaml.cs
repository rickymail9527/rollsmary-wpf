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

        public static readonly DependencyProperty TitleProperty = DependencyProperty.Register("Title", typeof(string), typeof(RoomRequestSummaryView));
        public string Title {
            get { return (string)this.GetValue(TitleProperty); }
            set { this.SetValue(TitleProperty, value); }
        }

        public static readonly DependencyProperty IsSummaryListVisibleProperty = DependencyProperty.Register("IsSummaryListVisible", typeof(bool), typeof(RoomRequestSummaryView), new FrameworkPropertyMetadata(true) { BindsTwoWayByDefault = true });
        public bool IsSummaryListVisible {
            get { return (bool)this.GetValue(IsSummaryListVisibleProperty); }
            set { this.SetValue(IsSummaryListVisibleProperty, value); }
        }

        public static readonly DependencyProperty SummaryListHeightProperty = DependencyProperty.Register("SummaryListHeight", typeof(double), typeof(RoomRequestSummaryView), new FrameworkPropertyMetadata(640.0));
        public double SummaryListHeight {
            get { return (double)this.GetValue(SummaryListHeightProperty); }
            set { this.SetValue(SummaryListHeightProperty, value); }
        }
    }
}
