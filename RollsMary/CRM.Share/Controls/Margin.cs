namespace System.Windows {
    public static class Margin {
        public static double GetLeft(DependencyObject obj) => (double)obj.GetValue(LeftProperty);
        public static void SetLeft(DependencyObject obj, double value) => obj.SetValue(LeftProperty, value);
        public static readonly DependencyProperty LeftProperty = DependencyProperty.RegisterAttached("Left", typeof(double), typeof(Margin), new FrameworkPropertyMetadata((sender, e) => {
            var element = sender as FrameworkElement;
            if (element != null) {
                var margin = element.Margin;
                margin.Left = (double)e.NewValue;
                element.Margin = margin;
            }
        }));

        public static double GetRight(DependencyObject obj) => (double)obj.GetValue(RightProperty);
        public static void SetRight(DependencyObject obj, double value) => obj.SetValue(RightProperty, value);
        public static readonly DependencyProperty RightProperty = DependencyProperty.RegisterAttached("Right", typeof(double), typeof(Margin), new FrameworkPropertyMetadata((sender, e) => {
            var element = sender as FrameworkElement;
            if (element != null) {
                var margin = element.Margin;
                margin.Right = (double)e.NewValue;
                element.Margin = margin;
            }
        }));

        public static double GetTop(DependencyObject obj) => (double)obj.GetValue(TopProperty);
        public static void SetTop(DependencyObject obj, double value) => obj.SetValue(TopProperty, value);
        public static readonly DependencyProperty TopProperty = DependencyProperty.RegisterAttached("Top", typeof(double), typeof(Margin), new FrameworkPropertyMetadata((sender, e) => {
            var element = sender as FrameworkElement;
            if (element != null) {
                var margin = element.Margin;
                margin.Top = (double)e.NewValue;
                element.Margin = margin;
            }
        }));

        public static double GetBottom(DependencyObject obj) => (double)obj.GetValue(BottomProperty);
        public static void SetBottom(DependencyObject obj, double value) => obj.SetValue(BottomProperty, value);
        public static readonly DependencyProperty BottomProperty = DependencyProperty.RegisterAttached("Bottom", typeof(double), typeof(Margin), new FrameworkPropertyMetadata((sender, e) => {
            var element = sender as FrameworkElement;
            if (element != null) {
                var margin = element.Margin;
                margin.Bottom = (double)e.NewValue;
                element.Margin = margin;
            }
        }));
    }
}
