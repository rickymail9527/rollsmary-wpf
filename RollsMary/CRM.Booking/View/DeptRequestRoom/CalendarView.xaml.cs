using System.Windows;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for CalendarView.xaml
    /// </summary>
    public partial class CalendarView : UserControl {
        public CalendarView() {
            InitializeComponent();
        }

        public static readonly DependencyProperty IsCalendarVisibleProperty = DependencyProperty.Register("IsCalendarVisible", typeof(bool), typeof(CalendarView), new FrameworkPropertyMetadata(true) { BindsTwoWayByDefault = true });
        public bool IsCalendarVisible {
            get { return (bool)this.GetValue(IsCalendarVisibleProperty); }
            set { this.SetValue(IsCalendarVisibleProperty, value); }
        }
    }
}
