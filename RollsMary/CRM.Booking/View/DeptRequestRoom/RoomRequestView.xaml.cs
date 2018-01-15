using CRM.Booking.Helper;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace CRM.Booking.View.DeptRequestRoom {
    /// <summary>
    /// Interaction logic for RoomRequestLst.xaml
    /// </summary>
    public partial class RoomRequestView : UserControl {
        public RoomRequestView() {
            InitializeComponent();
        }

        public static void SetBindingScrollViewer(DependencyObject obj, bool value) => obj.SetValue(RoomRequestView.BindingScrollViewerProperty, value);
        public static readonly DependencyProperty BindingScrollViewerProperty = DependencyProperty.RegisterAttached("BindingScrollViewer", typeof(bool), typeof(RoomRequestView), new FrameworkPropertyMetadata(false, (sender, e) => {
            var lv = sender as ListView;
            lv.Loaded += (sender0, e0) => {
                var reqView = lv.GetParent<RoomRequestView>();
                if (reqView != null) {
                    var sv = lv.Template.FindName("PART_ItemHost", lv) as ScrollViewer;
                    if (sv != null)
                        reqView.ScrollViewer = sv;
                }
            };
        }));

        private static readonly DependencyProperty ScrollViewerProperty = DependencyProperty.Register("ScrollViewer", typeof(ScrollViewer), typeof(RoomRequestView), new FrameworkPropertyMetadata((sender, e) => {
            var reqView = sender as RoomRequestView;
            var sv = e.NewValue as ScrollViewer;
            if (sv != null) {
                reqView.SetBinding(ViewportWidthProperty, new Binding { Source = sv, Path = new PropertyPath("ViewportWidth"), Mode = BindingMode.OneWay });
                reqView.SetBinding(ScrollableWidthProperty, new Binding { Source = sv, Path = new PropertyPath("ScrollableWidth"), Mode = BindingMode.OneWay });
            }
        }));
        private ScrollViewer ScrollViewer {
            get { return (ScrollViewer)this.GetValue(ScrollViewerProperty); }
            set { this.SetValue(ScrollViewerProperty, value); }
        }

        public static readonly DependencyProperty ScrollableWidthProperty = DependencyProperty.Register("ScrollableWidth", typeof(double), typeof(RoomRequestView));
        public double ScrollableWidth {
            get { return (double)this.GetValue(ScrollableWidthProperty); }
            set { this.SetValue(ScrollableWidthProperty, value); }
        }

        public static readonly DependencyProperty ViewportWidthProperty = DependencyProperty.Register("ViewportWidth", typeof(double), typeof(RoomRequestView), new FrameworkPropertyMetadata(0.0));
        public double ViewportWidth {
            get { return (double)this.GetValue(ViewportWidthProperty); }
            private set { this.SetValue(ViewportWidthProperty, value); }
        }

        public static readonly DependencyProperty HorizontalOffsetProperty = DependencyProperty.Register("HorizontalOffset", typeof(double), typeof(RoomRequestView), new FrameworkPropertyMetadata(0.0, (sender, e) => {
            var reqView = sender as RoomRequestView;
            reqView?.ScrollViewer?.ScrollToHorizontalOffset((double)e.NewValue);
        }));
        public double HorizontalOffset {
            get { return (double)this.GetValue(HorizontalOffsetProperty); }
            set { this.SetValue(HorizontalOffsetProperty, value); }
        }
    }
}
