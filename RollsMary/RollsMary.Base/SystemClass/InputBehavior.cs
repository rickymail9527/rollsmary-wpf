using System;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.SystemClass {
    public sealed class InputBehavior {
        public static void SetAutoFilter(DependencyObject obj, bool value) => obj.SetValue(InputBehavior.AutoFilterProperty, value);
        public static readonly DependencyProperty AutoFilterProperty = DependencyProperty.RegisterAttached(
            "AutoFilter", typeof(bool), typeof(InputBehavior), new FrameworkPropertyMetadata(false, (sender, e) => {
                UIElement element = sender as UIElement;
                if ((bool)e.NewValue) {
                    DataObject.AddPastingHandler(element, InputBehavior.OnPasting);
                    element.PreviewKeyDown += InputBehavior.OnPreviewKeyDown;
                    element.PreviewTextInput += InputBehavior.OnPreviewTextInput;
                } else {
                    DataObject.RemovePastingHandler(element, InputBehavior.OnPasting);
                    element.PreviewKeyDown -= InputBehavior.OnPreviewKeyDown;
                    element.PreviewTextInput -= InputBehavior.OnPreviewTextInput;
                }
            }));

        public static void SetAcceptsReturn(DependencyObject obj, bool value) => obj.SetValue(InputBehavior.AcceptsReturnProperty, value);
        public static readonly DependencyProperty AcceptsReturnProperty = DependencyProperty.RegisterAttached(
            "AcceptsReturn", typeof(bool), typeof(InputBehavior), new FrameworkPropertyMetadata(true, (sender, e) => {
                UIElement element = sender as UIElement;
                if (!(bool)e.NewValue) {
                    element.PreviewKeyDown += InputBehavior.OnResutrnKeyDown;
                } else {
                    element.PreviewKeyDown -= InputBehavior.OnResutrnKeyDown;
                }
            }));

        public static void SetFilter(DependencyObject obj, string value) => obj.SetValue(FilterProperty, value);
        private static string GetFilter(DependencyObject obj) => (string)obj.GetValue(FilterProperty);
        public static readonly DependencyProperty FilterProperty = DependencyProperty.RegisterAttached("Filter", typeof(string), typeof(InputBehavior));

        public static void SetIsSpaceEnabled(DependencyObject obj, bool value) => obj.SetValue(InputBehavior.IsSpaceEnabledProperty, value);
        private static bool GetIsSpaceEnabled(DependencyObject obj) => (bool)obj.GetValue(InputBehavior.IsSpaceEnabledProperty);
        public static readonly DependencyProperty IsSpaceEnabledProperty = DependencyProperty.RegisterAttached(
            "IsSpaceEnabled", typeof(bool), typeof(InputBehavior), new FrameworkPropertyMetadata(true));

        public static void SetIsChineseEnabled(DependencyObject obj, bool value) => obj.SetValue(InputBehavior.IsChineseEnabledProperty, value);
        public static readonly DependencyProperty IsChineseEnabledProperty = DependencyProperty.RegisterAttached(
            "IsChineseEnabled", typeof(bool), typeof(InputBehavior), new FrameworkPropertyMetadata(true, (sender, e) => {
                bool newValue = (bool)e.NewValue;
                UIElement element = sender as UIElement;
                InputMethod.SetIsInputMethodEnabled(element, newValue);
                InputLanguageManager.SetInputLanguage(element, new CultureInfo("en-US"));
            }));

        private static void OnPasting(object sender, DataObjectPastingEventArgs e) {
            string text = null;
            if (e.DataObject.GetDataPresent("UnicodeText"))
                text = e.DataObject.GetData("UnicodeText") as string;

            if (string.IsNullOrWhiteSpace(text)) {
                if (e.DataObject.GetDataPresent(typeof(string)))
                    text = e.DataObject.GetData(typeof(string)) as string;
            }

            if (!string.IsNullOrEmpty(text)) {

                if (!IsMatch(text, InputBehavior.GetFilter(sender as DependencyObject), InputBehavior.GetIsSpaceEnabled(sender as DependencyObject)))
                    e.CancelCommand();
            }
        }

        private static void OnResutrnKeyDown(object sender, KeyEventArgs e) {
            if (e.Key == Key.Return)
                e.Handled = true;
        }

        private static void OnPreviewKeyDown(object sender, KeyEventArgs e) {
            if (e.Key == Key.Space)
                e.Handled = !InputBehavior.GetIsSpaceEnabled(sender as DependencyObject);
        }

        private static void OnPreviewTextInput(object sender, TextCompositionEventArgs e) {
            DependencyObject obj = sender as DependencyObject;
            e.Handled = !IsMatch(e.Text, InputBehavior.GetFilter(obj), InputBehavior.GetIsSpaceEnabled(obj));
        }

        private static bool IsMatch(string text, string regex, bool isSpaceEnabled) {
            if (text == null) return false;

            if (regex == null) return true;

            if (isSpaceEnabled && Regex.IsMatch(text, "^[ ]{1,}$")) return true;

            return Regex.IsMatch(text, regex);
        }
    }
}
