using System.Windows;
using System.Windows.Media;

namespace RollsMary.Share.CRM.Helper {
    public static class Toggle {
        public static Brush GetTrueBackground(DependencyObject obj) => (Brush)obj.GetValue(TrueBackgroundProperty);
        public static void SetTrueBackground(DependencyObject obj, Brush value) => obj.SetValue(TrueBackgroundProperty, value);
        public static readonly DependencyProperty TrueBackgroundProperty = DependencyProperty.Register("TrueBackground", typeof(Brush), typeof(Toggle));

        public static Brush GetFalseBackground(DependencyObject obj) => (Brush)obj.GetValue(FalseBackgroundProperty);
        public static void SetFalseBackground(DependencyObject obj, Brush value) => obj.SetValue(FalseBackgroundProperty, value);
        public static readonly DependencyProperty FalseBackgroundProperty = DependencyProperty.Register("FalseBackground", typeof(Brush), typeof(Toggle));

        public static Brush GetTrueForeground(DependencyObject obj) => (Brush)obj.GetValue(TrueForegroundProperty);
        public static void SetTrueForeground(DependencyObject obj, Brush value) => obj.SetValue(TrueForegroundProperty, value);
        public static readonly DependencyProperty TrueForegroundProperty = DependencyProperty.Register("TrueForeground", typeof(Brush), typeof(Toggle));

        public static Brush GetFalseForeground(DependencyObject obj) => (Brush)obj.GetValue(FalseForegroundProperty);
        public static void SetFalseForeground(DependencyObject obj, Brush value) => obj.SetValue(FalseForegroundProperty, value);
        public static readonly DependencyProperty FalseForegroundProperty = DependencyProperty.Register("FalseForeground", typeof(Brush), typeof(Toggle));

        public static Brush GetTrueBorderBrush(DependencyObject obj) => (Brush)obj.GetValue(TrueBorderBrushProperty);
        public static void SetTrueBorderBrush(DependencyObject obj, Brush value) => obj.SetValue(TrueBorderBrushProperty, value);
        public static readonly DependencyProperty TrueBorderBrushProperty = DependencyProperty.Register("TrueBorderBrush", typeof(Brush), typeof(Toggle));

        public static Brush GetFalseBorderBrush(DependencyObject obj) => (Brush)obj.GetValue(FalseBorderBrushProperty);
        public static void SetFalseBorderBrush(DependencyObject obj, Brush value) => obj.SetValue(FalseBorderBrushProperty, value);
        public static readonly DependencyProperty FalseBorderBrushProperty = DependencyProperty.Register("FalseBorderBrush", typeof(Brush), typeof(Toggle));

        public static object GetTrueContent(DependencyObject obj) => obj.GetValue(TrueContentProperty);
        public static void SetTrueContent(DependencyObject obj, object value) => obj.SetValue(TrueContentProperty, value);
        public static readonly DependencyProperty TrueContentProperty = DependencyProperty.Register("TrueContent", typeof(object), typeof(Toggle));

        public static object GetFalseContent(DependencyObject obj) => obj.GetValue(FalseContentProperty);
        public static void SetFalseContent(DependencyObject obj, object value) => obj.SetValue(FalseContentProperty, value);
        public static readonly DependencyProperty FalseContentProperty = DependencyProperty.Register("FalseContent", typeof(object), typeof(Toggle));
    }
}
