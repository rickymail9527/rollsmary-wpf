using System.Windows;

namespace RollsMary.Share.CRM.Helper {
    public static class PopupProxy {
        public static bool GetIsOpened(DependencyObject obj) => (bool)obj.GetValue(PopupProxy.IsOpenedProperty);
        public static void SetIsOpened(DependencyObject obj, bool value) => obj.SetValue(PopupProxy.IsOpenedProperty, value);
        public static readonly DependencyProperty IsOpenedProperty = DependencyProperty.RegisterAttached("IsOpened", typeof(bool), typeof(PopupProxy));
    }
}
