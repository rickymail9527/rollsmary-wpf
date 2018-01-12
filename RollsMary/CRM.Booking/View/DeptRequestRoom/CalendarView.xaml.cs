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

        public static readonly DependencyProperty TitleProperty = DependencyProperty.Register("Title", typeof(string), typeof(CalendarView));
        public string Title {
            get { return (string)this.GetValue(TitleProperty); }
            set { this.SetValue(TitleProperty, value); }
        }

        public static readonly DependencyProperty IsCalendarVisibleProperty = DependencyProperty.Register("IsCalendarVisible", typeof(bool), typeof(CalendarView), new FrameworkPropertyMetadata(true));
        public bool IsCalendarVisible {
            get { return (bool)this.GetValue(IsCalendarVisibleProperty); }
            set { this.SetValue(IsCalendarVisibleProperty, value); }
        }

        public static readonly DependencyProperty CalendarHeightProperty = DependencyProperty.Register("CalendarHeight", typeof(double), typeof(CalendarView), new FrameworkPropertyMetadata(640.0));
        public double CalendarHeight {
            get { return (double)this.GetValue(CalendarHeightProperty); }
            set { this.SetValue(CalendarHeightProperty, value); }
        }
    }
}
