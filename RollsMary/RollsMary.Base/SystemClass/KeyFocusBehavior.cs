using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;

namespace RollsMary.Base.SystemClass {
    public class KeyFocusBehavior : Behavior<DockPanel> {

        protected override void OnAttached() {
            AssociatedObject.PreviewKeyDown += AssociatedObject_PreviewKeyDown;
        }

        private void AssociatedObject_PreviewKeyDown(object sender, KeyEventArgs e) {
            DockPanel _d = sender as DockPanel;
            if (_d == null)
                return;

            if (e.Key == Key.F1
            || e.Key == Key.F2
            || e.Key == Key.F3
            || e.Key == Key.F4
            || e.Key == Key.F5
            || e.Key == Key.F6
            || e.Key == Key.F7
            || e.Key == Key.F8
            || e.Key == Key.F9
            || e.Key == Key.F10
            || e.Key == Key.F11
            || e.Key == Key.F12) {
                //var request = new TraversalRequest(FocusNavigationDirection.Next);
                //request.Wrapped = true;
                //AssociatedObject.MoveFocus(request);
                _d.Focus();
            }
        }

        protected override void OnDetaching() {
            AssociatedObject.PreviewKeyDown -= AssociatedObject_PreviewKeyDown;
        }

    }
}
