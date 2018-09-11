using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Share.CRM.Helper {
    public static class TextBoxProxy {
        // 輸入Enter鍵更新到數據源
        public static bool GetBindEnterKey(DependencyObject obj) => (bool)obj.GetValue(BindEnterKeyProperty);
        public static void SetBindEnterKey(DependencyObject obj, bool value) => obj.SetValue(BindEnterKeyProperty, value);
        public static readonly DependencyProperty BindEnterKeyProperty = DependencyProperty.RegisterAttached("BindEnterKey", typeof(bool), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata((sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    _tb.PreviewKeyDown -= OnTextBoxPreviewKeyDown;
                    _tb.PreviewKeyDown += OnTextBoxPreviewKeyDown;
                }
            }));

        private static async void OnTextBoxPreviewKeyDown(object sender, KeyEventArgs e) {
            if (e.Key == Key.Enter) {
                var _tb = sender as TextBox;
                var _exp = _tb?.GetBindingExpression(TextBox.TextProperty);
                if (_exp != null) {
                    _exp.UpdateSource();
                } else {
                    _tb.Focusable = false;
                    System.Windows.Forms.Application.DoEvents();
                    await Task.Run(() => Thread.Sleep(50));
                    _tb.Focusable = true;
                    System.Windows.Forms.Application.DoEvents();
                    _tb.Focus();
                    _tb.SelectionStart = _tb.Text.Length;
                }
            }
        }

        #region MyRegion只能輸入數字
        public static string GetTargetNullValue(DependencyObject obj) => (string)obj.GetValue(TargetNullValueProperty);
        public static void SetTargetNullValue(DependencyObject obj, string value) => obj.SetValue(TargetNullValueProperty, value);
        public static readonly DependencyProperty TargetNullValueProperty = DependencyProperty.RegisterAttached("TargetNullValue", typeof(string), typeof(TextBoxProxy));

        public static bool GetIsNumberOnly(DependencyObject obj) => (bool)obj.GetValue(IsNumberOnlyProperty);
        public static void SetIsNumberOnly(DependencyObject obj, bool value) => obj.SetValue(IsNumberOnlyProperty, value);
        public static readonly DependencyProperty IsNumberOnlyProperty = DependencyProperty.RegisterAttached("IsNumberOnly", typeof(bool), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata((sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    if ((bool)e.NewValue) {
                        DataObject.AddPastingHandler(_tb, OnPasting);
                        _tb.PreviewTextInput += OnPreviewTextInput;
                        _tb.LostFocus += OnLostFocus;
                    } else {
                        DataObject.RemovePastingHandler(_tb, OnPasting);
                        _tb.PreviewTextInput -= OnPreviewTextInput;
                        _tb.LostFocus -= OnLostFocus;
                    }
                }
            }));

        private static void OnLostFocus(object sender, RoutedEventArgs e) {
            var _tb = sender as TextBox;
            if (_tb != null) {
                long _value = 0;
                var _exp = _tb.GetBindingExpression(TextBox.TextProperty);
                if (_exp != null) {
                    if (!long.TryParse(_tb.Text, out _value)) {
                        _tb.Text = GetTargetNullValue(_tb)?.ToString();
                    }
                } else {
                    if (!long.TryParse(_tb.Text, out _value)) {
                        _tb.Text = GetTargetNullValue(_tb)?.ToString();
                    }
                }
            }
        }

        private static void OnPasting(object sender, DataObjectPastingEventArgs e) {
            if (e.DataObject.GetDataPresent(typeof(string))) {
                string text = e.DataObject.GetData(typeof(string)) as string;

                if (!IsNumber(text))
                    e.CancelCommand();
            } else {
                e.CancelCommand();
            }
        }

        private static void OnPreviewTextInput(object sender, TextCompositionEventArgs e) {
            var _tb = sender as TextBox;
            e.Handled = (_tb.Text.Contains("-") && e.Text.Contains("-")) ? true : !IsNumber(e.Text);
        }

        private static bool IsNumber(string text) {
            return string.IsNullOrWhiteSpace(text) ? false : Regex.IsMatch(text, $"^-?\\.?[0-9]*$");
        }
        #endregion
    }
}
