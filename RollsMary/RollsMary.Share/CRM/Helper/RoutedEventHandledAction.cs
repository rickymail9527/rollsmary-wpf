using System.Windows;
using System.Windows.Interactivity;

namespace RollsMary.Share.CRM.Helper {
    public class RoutedEventHandledAction : TriggerAction<DependencyObject> {
        public static readonly DependencyProperty HandledProperty = DependencyProperty.Register(
            "Handled", typeof(bool), typeof(RoutedEventHandledAction), new PropertyMetadata(false));
        public bool Handled {
            get { return (bool)this.GetValue(HandledProperty); }
            set { this.SetValue(HandledProperty, value); }
        }

        protected override void Invoke(object parameter) {
            RoutedEventArgs e = parameter as RoutedEventArgs;
            if (e != null)
                e.Handled = this.Handled;
        }
    }
}
