using System.Globalization;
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

        #region 只能輸入數字
        public static string GetTargetNullValue(DependencyObject obj) => (string)obj.GetValue(TargetNullValueProperty);
        public static void SetTargetNullValue(DependencyObject obj, string value) => obj.SetValue(TargetNullValueProperty, value);
        public static readonly DependencyProperty TargetNullValueProperty = DependencyProperty.RegisterAttached("TargetNullValue", typeof(string), typeof(TextBoxProxy));

        // 只能輸入數字
        public static bool GetIsNumberOnly(DependencyObject obj) => (bool)obj.GetValue(IsNumberOnlyProperty);
        public static void SetIsNumberOnly(DependencyObject obj, bool value) => obj.SetValue(IsNumberOnlyProperty, value);
        public static readonly DependencyProperty IsNumberOnlyProperty = DependencyProperty.RegisterAttached("IsNumberOnly", typeof(bool), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata((sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    if ((bool)e.NewValue) {
                        // 不允許輸入空格
                        TextBoxProxy.SetIsWhiteSpaceEnabled(_tb, false);
                        // 不允許輸入中文
                        TextBoxProxy.SetIsChineseEnabled(_tb, false);
                        // 粘貼
                        DataObject.AddPastingHandler(_tb, OnPastingNumber);
                        // 失去焦點
                        FocusManager.AddLostFocusHandler(_tb, new RoutedEventHandler(OnLostFocus));
                        // 輸入字符
                        TextCompositionManager.AddPreviewTextInputHandler(_tb, new TextCompositionEventHandler(OnPreviewInputNumber));
                    } else {
                        TextBoxProxy.SetIsWhiteSpaceEnabled(_tb, true);
                        TextBoxProxy.SetIsChineseEnabled(_tb, true);
                        DataObject.RemovePastingHandler(_tb, OnPastingNumber);
                        FocusManager.RemoveLostFocusHandler(_tb, new RoutedEventHandler(OnLostFocus));
                        TextCompositionManager.RemovePreviewTextInputHandler(_tb, new TextCompositionEventHandler(OnPreviewInputNumber));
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

        private static void OnPastingNumber(object sender, DataObjectPastingEventArgs e) {
            if (e.DataObject.GetDataPresent(typeof(string))) {
                string text = e.DataObject.GetData(typeof(string)) as string;

                if (!IsNumber(text))
                    e.CancelCommand();
            } else {
                e.CancelCommand();
            }
        }

        private static void OnPreviewInputNumber(object sender, TextCompositionEventArgs e) {
            var _tb = sender as TextBox;
            e.Handled = (!string.IsNullOrWhiteSpace(_tb.Text) && e.Text.Contains("-")) ? true : !IsNumber(e.Text);
        }

        private static bool IsNumber(string text) {
            return string.IsNullOrWhiteSpace(text) ? false : Regex.IsMatch(text, $"^-?\\.?[0-9]*$");
        }
        #endregion

        #region 可輸入字符（正則表達式）
        // 是否允許輸入空格
        private static void SetIsWhiteSpaceEnabled(DependencyObject obj, bool value) => obj.SetValue(IsWhiteSpaceEnabledProperty, value);
        private static readonly DependencyProperty IsWhiteSpaceEnabledProperty = DependencyProperty.RegisterAttached("IsWhiteSpaceEnabled", typeof(bool), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata(true, (sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    if ((bool)e.NewValue) {
                        Keyboard.RemovePreviewKeyDownHandler(_tb, new KeyEventHandler(OnPreviewSpaceKeyDown));
                    } else {
                        Keyboard.AddPreviewKeyDownHandler(_tb, new KeyEventHandler(OnPreviewSpaceKeyDown));
                    }
                }
            }));

        private static void OnPreviewSpaceKeyDown(object sender, KeyEventArgs e) {
            if (e.Key == Key.Space)
                e.Handled = true;
        }

        // 是否允許輸入中文
        public static bool GetIsChineseEnabled(DependencyObject obj) => (bool)obj.GetValue(IsChineseEnabledProperty);
        public static void SetIsChineseEnabled(DependencyObject obj, bool value) => obj.SetValue(IsChineseEnabledProperty, value);
        public static readonly DependencyProperty IsChineseEnabledProperty = DependencyProperty.RegisterAttached("IsChineseEnabled", typeof(bool), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata(true, (sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    if ((bool)e.NewValue) {
                        InputMethod.SetIsInputMethodEnabled(_tb, true);
                        InputLanguageManager.SetRestoreInputLanguage(_tb, true);
                    } else {
                        // 不允許切換輸入法
                        InputMethod.SetIsInputMethodEnabled(_tb, false);
                        // 默認英文輸入法
                        InputLanguageManager.SetInputLanguage(_tb, new CultureInfo("en-US"));
                    }
                }
            }));

        // 可輸入字符（正則表達式）
        public static string GetRegex(DependencyObject obj) => (string)obj.GetValue(RegexProperty);
        public static void SetRegex(DependencyObject obj, string value) => obj.SetValue(RegexProperty, value);
        public static readonly DependencyProperty RegexProperty = DependencyProperty.RegisterAttached("Regex", typeof(string), typeof(TextBoxProxy),
            new FrameworkPropertyMetadata((sender, e) => {
                var _tb = sender as TextBox;
                if (_tb != null) {
                    TextBoxProxy.SetIsWhiteSpaceEnabled(_tb, true);
                    DataObject.RemovePastingHandler(_tb, OnPastingText);
                    TextCompositionManager.RemovePreviewTextInputHandler(_tb, new TextCompositionEventHandler(OnPreviewInputText));

                    // 禁止輸入空格
                    if (((string)e.NewValue)?.Contains(" ") == false)
                        TextBoxProxy.SetIsWhiteSpaceEnabled(_tb, false);

                    if (!string.IsNullOrWhiteSpace((string)e.NewValue)) {
                        // 粘貼
                        DataObject.AddPastingHandler(_tb, OnPastingText);
                        // 輸入字符
                        TextCompositionManager.AddPreviewTextInputHandler(_tb, new TextCompositionEventHandler(OnPreviewInputText));
                    }
                }
            }));

        private static void OnPastingText(object sender, DataObjectPastingEventArgs e) {
            if (e.DataObject.GetDataPresent(typeof(string))) {
                var _text = e.DataObject.GetData(typeof(string)) as string;
                var _tb = sender as TextBox;
                if (!Regex.IsMatch(_text ?? string.Empty, GetRegex(_tb)))
                    e.CancelCommand();
            } else {
                e.CancelCommand();
            }
        }

        private static void OnPreviewInputText(object sender, TextCompositionEventArgs e) {
            var _tb = sender as TextBox;
            e.Handled = !Regex.IsMatch(e.Text ?? string.Empty, GetRegex(_tb));
            if (e.Handled && !string.IsNullOrEmpty(e.Text)) {
                _tb.Text = _tb.Text.Replace(e.Text, string.Empty);
                _tb.SelectionStart = _tb.Text.Length;
            }
        }
        #endregion
    }
}
