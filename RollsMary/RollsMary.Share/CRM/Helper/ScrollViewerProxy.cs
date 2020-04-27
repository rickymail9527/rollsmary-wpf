using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;

namespace RollsMary.Share.CRM.Helper {
    public static class ScrollViewerProxy {
        // 當發現有Popup彈出時，阻止Popup外層的ScrollViewer滾動
        public static bool GetCanScroll(DependencyObject obj) => (bool)obj.GetValue(ScrollViewerProxy.CanScrollProperty);
        public static void SetCanScroll(DependencyObject obj, bool value) => obj.SetValue(ScrollViewerProxy.CanScrollProperty, value);
        public static readonly DependencyProperty CanScrollProperty = DependencyProperty.RegisterAttached("CanScroll", typeof(bool), typeof(ScrollViewerProxy),
            new FrameworkPropertyMetadata(true, (sender, e) => {
                var _sv = sender as ScrollViewer;
                var _newValue = (bool)e.NewValue;

                if (_sv != null) {
                    _sv.PreviewMouseWheel -= OnPreviewMouseWheel;
                    if (!_newValue)
                        _sv.PreviewMouseWheel += OnPreviewMouseWheel;
                }
            }));

        private static void OnPreviewMouseWheel(object sender, MouseWheelEventArgs e) {
            e.Handled = Visual.FindVisualAncestor(e.OriginalSource as FrameworkElement, typeof(Popup), 1) == null;
        }
    }
}
