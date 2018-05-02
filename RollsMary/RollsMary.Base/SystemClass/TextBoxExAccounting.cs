using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;

namespace RollsMary.Base.SystemClass {
    public class TextBoxExAccounting : TextBox {
        //protected override void OnTextChanged(TextChangedEventArgs e) {
        //    base.OnTextChanged(e);
        //    max
        //}


        protected override void OnGotFocus(RoutedEventArgs e) {
            base.OnGotFocus(e);
            SelectAll();
            //GotKeyboardFocus += AssociatedObjectGotKeyboardFocus;
            GotMouseCapture += AssociatedObjectGotMouseCapture;
            PreviewMouseLeftButtonDown += AssociatedObjectPreviewMouseLeftButtonDown;

            PreviewTextInput += OnPreviewTextInput;

            //DataObject.AddPastingHandler(AssociatedObject , OnPaste);
        }
        //protected override void OnAttached() {
        //    base.OnAttached();
        //    AssociatedObject.GotKeyboardFocus += AssociatedObjectGotKeyboardFocus;
        //    AssociatedObject.GotMouseCapture += AssociatedObjectGotMouseCapture;
        //    AssociatedObject.PreviewMouseLeftButtonDown += AssociatedObjectPreviewMouseLeftButtonDown;
        //}

        protected override void OnLostFocus(RoutedEventArgs e) {
            base.OnLostFocus(e);
            //GotKeyboardFocus -= AssociatedObjectGotKeyboardFocus;
            GotMouseCapture -= AssociatedObjectGotMouseCapture;
            PreviewMouseLeftButtonDown -= AssociatedObjectPreviewMouseLeftButtonDown;
            PreviewTextInput -= OnPreviewTextInput;

            string text = this.Text;
            double value = 0;
            double.TryParse(text, out value);

            if (value < MinTextValue) {
                this.Text = MinTextValue.ToString();
            }
            //return MinimumValue;

            if (value > MaxTextValue) {
                this.Text = MaxTextValue.ToString();
            }   //return MaximumValue;
        }
        //protected override void OnDetaching() {
        //    base.OnDetaching();
        //    AssociatedObject.GotKeyboardFocus -= AssociatedObjectGotKeyboardFocus;
        //    AssociatedObject.GotMouseCapture -= AssociatedObjectGotMouseCapture;
        //    AssociatedObject.PreviewMouseLeftButtonDown -= AssociatedObjectPreviewMouseLeftButtonDown;
        //}

        private void AssociatedObjectGotKeyboardFocus(object sender,
            System.Windows.Input.KeyboardFocusChangedEventArgs e) {
            SelectAll();
        }

        private void AssociatedObjectGotMouseCapture(object sender,
            System.Windows.Input.MouseEventArgs e) {
            SelectAll();
        }

        private void AssociatedObjectPreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            if (!IsKeyboardFocusWithin) {
                Focus();
                e.Handled = true;
            }
        }

        //Characters TextBox Behavior
        public static readonly DependencyProperty RegularTextProperty =
        DependencyProperty.Register("RegularText", typeof(string), typeof(AllowableCharactersTextBoxBehavior),
        new FrameworkPropertyMetadata("^[0-9.\\-]+$"));
        public string RegularText {
            get {
                return (string)base.GetValue(RegularTextProperty);
            }
            set {
                base.SetValue(RegularTextProperty, value);
            }
        }

        public static readonly DependencyProperty MaxTextLengthProperty =
            DependencyProperty.Register("MaxTextLength", typeof(int), typeof(AllowableCharactersTextBoxBehavior),
            new FrameworkPropertyMetadata(150));
        public int MaxTextLength {
            get {
                return (int)base.GetValue(MaxTextLengthProperty);
            }
            set {
                base.SetValue(MaxTextLengthProperty, value);
            }
        }

        private void OnPaste(object sender, DataObjectPastingEventArgs e) {
            if (e.DataObject.GetDataPresent(DataFormats.Text)) {
                string text = Convert.ToString(e.DataObject.GetData(DataFormats.Text));

                if (!IsValid(text, true)) {
                    e.CancelCommand();
                }
            } else {
                e.CancelCommand();
            }
        }

        void OnPreviewTextInput(object sender, System.Windows.Input.TextCompositionEventArgs e) {
            if (!IsValid(e.Text, false)) {
                e.Handled = true;
                return;
            }
            //if (!ValidateLimits(e.Text, sender)) {
            //    e.Handled = true;
            //    return;
            //}
        }


        private bool IsValid(string newText, bool paste) {
            return !ExceedsMaxLength(newText, paste) && Regex.IsMatch(newText, RegularText);
        }

        private bool ExceedsMaxLength(string newText, bool paste) {
            if (MaxTextLength == 0) return false;

            return LengthOfModifiedText(newText, paste) > MaxTextLength;
        }

        private int LengthOfModifiedText(string newText, bool paste) {
            var countOfSelectedChars = this.SelectedText.Length;
            var caretIndex = this.CaretIndex;
            string text = this.Text;

            if (countOfSelectedChars > 0 || paste) {
                text = text.Remove(caretIndex, countOfSelectedChars);
                return text.Length + newText.Length;
            } else {
                var insert = Keyboard.IsKeyToggled(Key.Insert);

                return insert && caretIndex < text.Length ? text.Length : text.Length + newText.Length;
            }
        }

        private bool ValidateLimits(string newText, object sender) {
            TextBox _this = (sender as TextBox);
            var countOfSelectedChars = this.SelectedText.Length;
            var caretIndex = this.CaretIndex;
            string text = this.Text;
            text = text.Remove(this.SelectionStart, this.SelectionLength);
            double value = 0;
            double.TryParse(text + newText, out value);

            if (!MinTextValue.Equals(double.NaN)) {
                if (value < MinTextValue) {
                    _this.Text = MinTextValue.ToString();
                    return false;
                }
                //return MinimumValue;
            }

            if (!MaxTextValue.Equals(double.NaN)) {
                if (value > MaxTextValue) {
                    _this.Text = MaxTextValue.ToString();
                    return false;
                }   //return MaximumValue;
            }

            return true;
        }

        #region MinimumValue Property
        public double MinTextValue {
            get { return (double)base.GetValue(MinTextValueProperty); }
            set { base.SetValue(MinTextValueProperty, value); }
        }

        public static readonly DependencyProperty MinTextValueProperty =
            DependencyProperty.Register(
                "MinTextValue",
                typeof(double),
                typeof(AllowableCharactersTextBoxBehavior),
                new FrameworkPropertyMetadata(Share.Global.Constants.ConstantString.FloatMin)
                );
        public double MaxTextValue {
            get { return (double)base.GetValue(MaxTextValueProperty); }
            set { base.SetValue(MaxTextValueProperty, value); }
        }

        public static readonly DependencyProperty MaxTextValueProperty =
            DependencyProperty.Register(
                "MaxTextValue",
                typeof(double),
                typeof(AllowableCharactersTextBoxBehavior),
                new FrameworkPropertyMetadata(Share.Global.Constants.ConstantString.FloatMax)
                );
        #endregion
    }
}
