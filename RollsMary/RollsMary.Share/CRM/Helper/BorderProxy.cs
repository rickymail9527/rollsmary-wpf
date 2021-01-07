using System.Windows;
using System.Windows.Media;

namespace RollsMary.Share.CRM.Helper {
    public static class BorderProxy {
        public static CornerRadius GetCornerRadius(DependencyObject obj) => (CornerRadius)obj.GetValue(CornerRadiusProperty);
        public static void SetCornerRadius(DependencyObject obj, CornerRadius value) => obj.SetValue(CornerRadiusProperty, value);
        public static readonly DependencyProperty CornerRadiusProperty = DependencyProperty.RegisterAttached("CornerRadius", typeof(CornerRadius), typeof(BorderProxy));

        public static double GetRadiusX(DependencyObject obj) => (double)obj.GetValue(RadiusXProperty);
        public static void SetRadiusX(DependencyObject obj, double value) => obj.SetValue(RadiusXProperty, value);
        public static readonly DependencyProperty RadiusXProperty = DependencyProperty.RegisterAttached("RadiusX", typeof(double), typeof(BorderProxy), new FrameworkPropertyMetadata((sender, e) => {
            var _ui = sender as FrameworkElement;
            if (_ui != null) {
                _ui.SizeChanged -= OnSizeChanged;
                _ui.SizeChanged += OnSizeChanged;

                SetClip(_ui);
            }
        }));

        public static double GetRadiusY(DependencyObject obj) => (double)obj.GetValue(RadiusYProperty);
        public static void SetRadiusY(DependencyObject obj, double value) => obj.SetValue(RadiusYProperty, value);
        public static readonly DependencyProperty RadiusYProperty = DependencyProperty.RegisterAttached("RadiusY", typeof(double), typeof(BorderProxy), new FrameworkPropertyMetadata((sender, e) => {
            var _ui = sender as FrameworkElement;
            if (_ui != null) {
                _ui.SizeChanged -= OnSizeChanged;
                _ui.SizeChanged += OnSizeChanged;

                SetClip(_ui);
            }
        }));

        private static void OnSizeChanged(object sender, SizeChangedEventArgs e) {
            SetClip(sender as FrameworkElement);
        }

        private static void SetClip(FrameworkElement _ui) {
            if (_ui != null) {
                double _radiusX = GetRadiusX(_ui);
                double _radiusY = GetRadiusY(_ui);

                _ui.Clip = new RectangleGeometry(new Rect(0, 0, _ui.ActualWidth, _ui.ActualHeight), _radiusX, _radiusY);
            }
        }
    }
}
