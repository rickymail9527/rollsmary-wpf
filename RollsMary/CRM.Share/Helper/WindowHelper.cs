using System.Windows;
using System.Windows.Forms;

namespace CRM.Share.Helper {
    public class WindowHelper : DependencyObject {
        public static bool GetAutoCenterScreen(DependencyObject obj) => (bool)obj.GetValue(WindowHelper.AutoCenterScreenProperty);
        public static void SetAutoCenterScreen(DependencyObject obj, bool value) => obj.SetValue(WindowHelper.AutoCenterScreenProperty, value);
        public static readonly DependencyProperty AutoCenterScreenProperty = DependencyProperty.RegisterAttached(
            "AutoCenterScreen", typeof(bool), typeof(DependencyObject), new FrameworkPropertyMetadata((sender, e) => {
                OnAutoCenterScreen_PropertyChanged(sender, (bool)e.NewValue);
            }));

        private static void OnAutoCenterScreen_PropertyChanged(DependencyObject sender, bool newValue) {
            var ui = sender as FrameworkElement;
            if (ui != null && newValue) {
                ui.Loaded += (sender0, e0) => {
                    sender = sender0 as DependencyObject;
                    UpdateWindowPosition(sender as Window ?? (Window.GetWindow(sender)));
                };

                UpdateWindowPosition(sender as Window ?? (Window.GetWindow(sender)));
            }
        }

        private static void UpdateWindowPosition(Window window) {
            if (window != null) {
                int screenHeight = SystemInformation.WorkingArea.Height;
                int screenWidth = SystemInformation.WorkingArea.Width;

                double top = (screenHeight - window.ActualHeight) / 2;
                double left = (screenWidth - window.ActualWidth) / 2;

                window.Top = top > 0 ? top : 0;
                window.Left = left > 0 ? left : 0;
            }
        }
    }
}
