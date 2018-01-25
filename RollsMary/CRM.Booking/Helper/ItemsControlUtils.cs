using System.Collections;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;

namespace CRM.Booking.Helper {
    public static class ItemsControlUtils {
        public static bool GetCanResizeColumn(DependencyObject obj) => (bool)obj.GetValue(ItemsControlUtils.CanResizeColumnProperty);
        public static void SetCanResizeColumn(DependencyObject obj, bool value) => obj.SetValue(ItemsControlUtils.CanResizeColumnProperty, value);
        public static readonly DependencyProperty CanResizeColumnProperty = DependencyProperty.RegisterAttached("CanResizeColumn", typeof(bool), typeof(ItemsControlUtils));

        public static bool GetRaisePreviewMouseWheelEvent(DependencyObject obj) => (bool)obj.GetValue(ItemsControlUtils.RaisePreviewMouseWheelEventProperty);
        public static void SetRaisePreviewMouseWheelEvent(DependencyObject obj, bool value) => obj.SetValue(ItemsControlUtils.RaisePreviewMouseWheelEventProperty, value);
        public static readonly DependencyProperty RaisePreviewMouseWheelEventProperty = DependencyProperty.RegisterAttached("RaisePreviewMouseWheelEvent", typeof(bool), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(false, (sender, e) => {
            var fe = sender as FrameworkElement;

            if (fe != null && (bool)e.NewValue) {
                fe.PreviewMouseWheel += OnPreviewMouseWheel;
            } else {
                fe.PreviewMouseWheel -= OnPreviewMouseWheel;
            }
        }));

        private static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            if (sender is ItemsControl || sender is ScrollViewer) {
                var s = sender as ScrollViewer;
                if (s == null || s.ScrollableHeight <= 0) {
                    var parentScrollViewer = (sender as DependencyObject).GetParent<ScrollViewer>();

                    parentScrollViewer?.RaiseEvent(new MouseWheelEventArgs(e.MouseDevice, e.Timestamp, e.Delta) {
                        RoutedEvent = UIElement.MouseWheelEvent,
                        Source = sender
                    });
                }
            }
        }

        #region GridViewColumn CellTemplate Margin(system default value [6,0])
        public static Thickness GetContentMargin(DependencyObject obj) => (Thickness)obj.GetValue(ContentMarginProperty);
        public static void SetContentMargin(DependencyObject obj, Thickness value) => obj.SetValue(ContentMarginProperty, value);
        public static readonly DependencyProperty ContentMarginProperty = DependencyProperty.RegisterAttached("ContentMargin", typeof(Thickness), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(new Thickness(6, 0, 6, 0), (sender, e) => {
            var fe = sender as FrameworkElement;
            if (fe != null) {
                if (fe.IsLoaded)
                    SetMargin(fe, (Thickness)e.NewValue);
                else
                    fe.Loaded += (sender0, e0) => SetMargin(fe, (Thickness)e.NewValue);
            }
        }));

        private static void SetMargin(FrameworkElement fe, Thickness margin) {
            if (fe != null) {
                if (fe is GridViewRowPresenter) {
                    foreach (var item in LogicalTreeHelper.GetChildren(fe)) {
                        var cell = item as FrameworkElement;
                        if (cell != null)
                            cell.Margin = margin;
                    }
                } else {
                    fe.Margin = margin;
                }
            }
        }
        #endregion

        #region ListItem只讀
        public static bool GetIsReadOnly(DependencyObject obj) => (bool)obj.GetValue(IsReadOnlyProperty);
        public static void SetIsReadOnly(DependencyObject obj, bool value) => obj.SetValue(IsReadOnlyProperty, value);
        public static readonly DependencyProperty IsReadOnlyProperty = DependencyProperty.RegisterAttached("IsReadOnly", typeof(bool), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(false));
        #endregion

        #region Auto ComboBox Filter
        public static string GetText(DependencyObject obj) => (string)obj.GetValue(TextProperty);
        public static void SetText(DependencyObject obj, string value) => obj.SetValue(TextProperty, value);
        public static readonly DependencyProperty TextProperty = DependencyProperty.RegisterAttached("Text", typeof(string), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(string.Empty, (sender, e) => {
            var itemsControl = sender as ItemsControl;
            if (itemsControl != null) {
                OnTextChanged(itemsControl, e);
            }
        }));

        public static IEnumerable GetItemsSource(DependencyObject obj) => (IEnumerable)obj.GetValue(ItemsSourceProperty);
        public static void SetItemsSource(DependencyObject obj, IEnumerable value) => obj.SetValue(ItemsSourceProperty, value);
        public static DependencyProperty ItemsSourceProperty = DependencyProperty.RegisterAttached("ItemsSource", typeof(IEnumerable), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(null, (sender, e) => {
            var control = sender as ItemsControl;
            if (control != null) {
                (control as IContainItemStorage).Clear();
                control.ItemsSource = (IEnumerable)e.NewValue;
            }
        }));

        public static IItemsFilter GetItemsFilter(DependencyObject obj) => (IItemsFilter)obj.GetValue(ItemsFilterProperty);
        public static void SetItemsFilter(DependencyObject obj, IItemsFilter value) => obj.SetValue(ItemsFilterProperty, value);
        public static readonly DependencyProperty ItemsFilterProperty = DependencyProperty.RegisterAttached("ItemsFilter", typeof(IItemsFilter), typeof(ItemsControlUtils));

        private static void OnTextChanged(DependencyObject sender, DependencyPropertyChangedEventArgs e) {
            var control = sender as ItemsControl;
            (control as IContainItemStorage).Clear();
            var filter = GetItemsFilter(control);
            var itemsSource = GetItemsSource(control);
            if (filter == null) {
                control.ItemsSource = itemsSource;
            } else {
                control.ItemsSource = filter.Fitted(itemsSource, (string)e.NewValue);
            }
        }
        #endregion

        #region 是否可以為空，如果不允許為空，當值為空時，選擇上一次的有效值
        private static object GetSelectedItem(DependencyObject obj) => obj.GetValue(SelectedItemProperty);
        private static void SetSelectedItem(DependencyObject obj, object value) => obj.SetValue(SelectedItemProperty, value);
        private static readonly DependencyProperty SelectedItemProperty = DependencyProperty.RegisterAttached("SelectedItem", typeof(object), typeof(ItemsControlUtils));

        public static bool GetAllowNull(DependencyObject obj) => (bool)obj.GetValue(AllowNullProperty);
        public static void SetAllowNull(DependencyObject obj, bool value) => obj.SetValue(AllowNullProperty, value);
        public static readonly DependencyProperty AllowNullProperty = DependencyProperty.RegisterAttached("AllowNull", typeof(bool), typeof(ItemsControlUtils), new FrameworkPropertyMetadata(true, (sender, e) => {
            var selector = sender as Selector;
            if (selector != null) {
                selector.SelectionChanged -= Selector_SelectionChanged;
                selector.LostFocus -= Selector_LostFocus;

                if (!(bool)e.NewValue) {
                    selector.SelectionChanged += Selector_SelectionChanged;
                    selector.LostFocus += Selector_LostFocus;
                }
            }
        }));

        private static void Selector_SelectionChanged(object sender, SelectionChangedEventArgs e) {
            if (e.AddedItems.Count > 0) {
                SetSelectedItem(sender as DependencyObject, e.AddedItems[0]);
            }
        }

        private static void Selector_LostFocus(object sender, RoutedEventArgs e) {
            var selector = sender as Selector;
            if (selector.SelectedItem == null)
                selector.SelectedItem = GetSelectedItem(selector);
        }
        #endregion
    }

    public interface IItemsFilter {
        IEnumerable Fitted(IEnumerable itemsSource, string text);
    }
}
