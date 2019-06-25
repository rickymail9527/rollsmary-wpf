using System.Windows;
using System.Windows.Controls;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for WeekCalendarView.xaml
    /// </summary>
    public partial class WeekCalendarView : UserControl {
        public WeekCalendarView() {
            InitializeComponent();
        }

        public static readonly DependencyProperty IsWeekCalendarVisibleProperty = DependencyProperty.Register("IsWeekCalendarVisible", typeof(bool), typeof(WeekCalendarView), new FrameworkPropertyMetadata(true) { BindsTwoWayByDefault = true });
        public bool IsWeekCalendarVisible {
            get { return (bool)this.GetValue(IsWeekCalendarVisibleProperty); }
            set { this.SetValue(IsWeekCalendarVisibleProperty, value); }
        }

        public static readonly DependencyProperty WeekCalendarTypeProperty = DependencyProperty.Register("WeekCalendarType", typeof(string), typeof(WeekCalendarView));
        public string WeekCalendarType {
            get { return (string)this.GetValue(WeekCalendarTypeProperty); }
            set { this.SetValue(WeekCalendarTypeProperty, value); }
        }
    }
}
