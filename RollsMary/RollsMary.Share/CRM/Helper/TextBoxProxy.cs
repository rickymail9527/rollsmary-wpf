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
    }
}
