using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Interactivity;
using System.Text.RegularExpressions;
using System.Windows.Input;

namespace RollsMary.Base.SystemClass {
    public class AllowableCharactersTextBoxBehavior : Behavior<TextBox> {
        public static readonly DependencyProperty RegularExpressionProperty =
             DependencyProperty.Register("RegularExpression", typeof(string), typeof(AllowableCharactersTextBoxBehavior),
             new FrameworkPropertyMetadata(".*"));
        public string RegularExpression {
            get {
                return (string)base.GetValue(RegularExpressionProperty);
            }
            set {
                base.SetValue(RegularExpressionProperty, value);
            }
        }

        public static readonly DependencyProperty MaxLengthProperty =
            DependencyProperty.Register("MaxLength", typeof(int), typeof(AllowableCharactersTextBoxBehavior),
            new FrameworkPropertyMetadata(int.MinValue));
        public int MaxLength {
            get {
                return (int)base.GetValue(MaxLengthProperty);
            }
            set {
                base.SetValue(MaxLengthProperty, value);
            }
        }

        protected override void OnAttached() {
            base.OnAttached();
            AssociatedObject.PreviewTextInput += OnPreviewTextInput;
            DataObject.AddPastingHandler(AssociatedObject, OnPaste);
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
            if (!IsValid(e.Text, false)){
                e.Handled = true;
                return;
            }
            if(!ValidateLimits(e.Text, sender)) {
                e.Handled = true;
                return;
            }
        }

        //void OnPreviewTextInput(object sender, System.Windows.Input.TextCompositionEventArgs e) {
        //    e.Handled = !IsValid(e.Text, false);
        //}

        protected override void OnDetaching() {
            base.OnDetaching();
            AssociatedObject.PreviewTextInput -= OnPreviewTextInput;
            DataObject.RemovePastingHandler(AssociatedObject, OnPaste);
        }

        private bool IsValid(string newText, bool paste) {
            return !ExceedsMaxLength(newText, paste) && Regex.IsMatch(newText, RegularExpression);
        }

        private bool ExceedsMaxLength(string newText, bool paste) {
            if (MaxLength == 0) return false;

            return LengthOfModifiedText(newText, paste) > MaxLength;
        }

        private int LengthOfModifiedText(string newText, bool paste) {
            var countOfSelectedChars = this.AssociatedObject.SelectedText.Length;
            var caretIndex = this.AssociatedObject.CaretIndex;
            string text = this.AssociatedObject.Text;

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
            var countOfSelectedChars = this.AssociatedObject.SelectedText.Length;
            var caretIndex = this.AssociatedObject.CaretIndex;
            string text = this.AssociatedObject.Text;
            text = text.Remove(this.AssociatedObject.SelectionStart, this.AssociatedObject.SelectionLength);
            double value = 0;
            double.TryParse(text + newText, out value);

            if (!MinimumValue.Equals(double.NaN)) {
                if (value < MinimumValue) {
                    _this.Text = MinimumValue.ToString(); 
                    return false;
                }
                    //return MinimumValue;
            }

            if (!MaximumValue.Equals(double.NaN)) {
                if (value > MaximumValue) {
                    _this.Text = MaximumValue.ToString();
                    return false;
                }   //return MaximumValue;
            }

            return true;
        }

        #region MinimumValue Property

        //public static double GetMinimumValue(DependencyObject obj) {
        //    return (double)obj.GetValue(MinimumValueProperty);
        //}

        //public static void SetMinimumValue(DependencyObject obj, double value) {
        //    obj.SetValue(MinimumValueProperty, value);
        //}

        public double MinimumValue {
            get { return (double)base.GetValue(MinimumValueProperty); }
            set { base.SetValue(MinimumValueProperty, value); }
        }

        public static readonly DependencyProperty MinimumValueProperty =
            DependencyProperty.Register(
                "MinimumValue",
                typeof(double),
                typeof(AllowableCharactersTextBoxBehavior),
                new FrameworkPropertyMetadata(double.NaN)
                );

        //private static void MinimumValueChangedCallback(DependencyObject d, DependencyPropertyChangedEventArgs e) {
        //    TextBox _this = (d as TextBox);
        //    ValidateTextBox(_this);
        //}
        #endregion

        #region MaximumValue Property

        //public static double GetMaximumValue(DependencyObject obj) {
        //    return (double)obj.GetValue(MaximumValueProperty);
        //}

        //public static void SetMaximumValue(DependencyObject obj, double value) {
        //    obj.SetValue(MaximumValueProperty, value);
        //}
        public double MaximumValue {
            get { return (double)base.GetValue(MaximumValueProperty); }
            set { base.SetValue(MaximumValueProperty, value); }
        }

        public static readonly DependencyProperty MaximumValueProperty =
            DependencyProperty.Register(
                "MaximumValue",
                typeof(double),
                typeof(AllowableCharactersTextBoxBehavior),
                new FrameworkPropertyMetadata(double.NaN)
                );

        //private static void MaximumValueChangedCallback(DependencyObject d, DependencyPropertyChangedEventArgs e) {
        //    TextBox _this = (d as TextBox);
        //    ValidateTextBox(_this);
        //}
        #endregion
    }
}