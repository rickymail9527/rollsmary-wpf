using DevExpress.Xpf.Grid;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;

namespace RollsMary.Base.SystemClass {
    public sealed class IgnoreMouseWheelBehavior : Behavior<ListBox> {
        public static bool GetIgnoreMouseWheel(ListBox gridItem) {
            return (bool)gridItem.GetValue(IgnoreMouseWheelProperty);
        }

        public static void SetIgnoreMouseWheel(ListBox gridItem, bool value) {
            gridItem.SetValue(IgnoreMouseWheelProperty, value);
        }

        public static readonly DependencyProperty IgnoreMouseWheelProperty =
            DependencyProperty.RegisterAttached("IgnoreMouseWheel", typeof(bool),
            typeof(IgnoreMouseWheelBehavior), new UIPropertyMetadata(false, OnIgnoreMouseWheelChanged));

        static void OnIgnoreMouseWheelChanged(DependencyObject depObj, DependencyPropertyChangedEventArgs e) {
            var item = depObj as ListBox;
            if (item == null)
                return;

            if (e.NewValue is bool == false)
                return;

            if ((bool)e.NewValue)
                item.PreviewMouseWheel += OnPreviewMouseWheel;
            else
                item.PreviewMouseWheel -= OnPreviewMouseWheel;
        }

        static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            e.Handled = true;

            var e2 = new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) { RoutedEvent = UIElement.MouseWheelEvent };

            var gv = sender as ListBox;
            if (gv != null) gv.RaiseEvent(e2);
        }
    }

    public sealed class IgnoreMouseWheelBehaviorGridCtr : Behavior<GridControl> {
        public static bool GetIgnoreMouseWheel(GridControl gridItem) {
            return (bool)gridItem.GetValue(IgnoreMouseWheelProperty);
        }

        public static void SetIgnoreMouseWheel(GridControl gridItem, bool value) {
            gridItem.SetValue(IgnoreMouseWheelProperty, value);
        }

        public static readonly DependencyProperty IgnoreMouseWheelProperty =
            DependencyProperty.RegisterAttached("IgnoreMouseWheel", typeof(bool),
            typeof(IgnoreMouseWheelBehaviorGridCtr), new UIPropertyMetadata(false, OnIgnoreMouseWheelChanged));

        static void OnIgnoreMouseWheelChanged(DependencyObject depObj, DependencyPropertyChangedEventArgs e) {
            var item = depObj as GridControl;
            if (item == null)
                return;

            if (e.NewValue is bool == false)
                return;

            if ((bool)e.NewValue)
                item.PreviewMouseWheel += OnPreviewMouseWheel;
            else
                item.PreviewMouseWheel -= OnPreviewMouseWheel;
        }

        static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            e.Handled = true;

            var e2 = new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) { RoutedEvent = UIElement.MouseWheelEvent };

            var gv = sender as GridControl;
            if (gv != null) gv.RaiseEvent(e2);
        }
    }


    public sealed class IgnoreMouseWheelGridBehavior : Behavior<Grid> {
        public static bool GetIgnoreMouseWheel(Grid gridItem) {
            return (bool)gridItem.GetValue(IgnoreMouseWheelProperty);
        }

        public static void SetIgnoreMouseWheel(Grid gridItem, bool value) {
            gridItem.SetValue(IgnoreMouseWheelProperty, value);
        }

        public static readonly DependencyProperty IgnoreMouseWheelProperty =
            DependencyProperty.RegisterAttached("IgnoreMouseWheel", typeof(bool),
            typeof(IgnoreMouseWheelGridBehavior), new UIPropertyMetadata(false, OnIgnoreMouseWheelChanged));

        static void OnIgnoreMouseWheelChanged(DependencyObject depObj, DependencyPropertyChangedEventArgs e) {
            var item = depObj as Grid;
            if (item == null)
                return;

            if (e.NewValue is bool == false)
                return;

            if ((bool)e.NewValue)
                item.PreviewMouseWheel += OnPreviewMouseWheel;
            else
                item.PreviewMouseWheel -= OnPreviewMouseWheel;
        }

        static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            e.Handled = true;

            var e2 = new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) { RoutedEvent = UIElement.MouseWheelEvent };

            var gv = sender as Grid;
            if (gv != null) gv.RaiseEvent(e2);
        }
    }
}
