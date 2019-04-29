using RollsMary.Base.View;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;

namespace RollsMary.Base.SystemClass {
    public class KeyForwardBehavior : Behavior<Window> {

        protected override void OnAttached() {
            AssociatedObject.PreviewKeyDown += AssociatedObject_PreviewKeyDown;
        }

        private void AssociatedObject_PreviewKeyDown(object sender, KeyEventArgs e) {
            Window _w = sender as Window;
            if (_w == null)
                return;

            DockPanel _d = _w.Content as DockPanel;
            if (_d == null)
                return;

            var _ccList = _d.Children.OfType<ContentControl>();
            foreach (ContentControl _cci in _ccList) {
                BaseCore _bc = _cci.Content as BaseCore;

                if (_bc != null && _bc.Content != null) {
                    if (_bc.InputBindings != null && _bc.InputBindings.Count > 0) {
                        foreach (InputBinding _ib in _bc.InputBindings) {
                            KeyBinding _kb = _ib as KeyBinding;
                            if (_kb != null) {
                                if (_kb.Key == e.Key && _kb.Command != null)
                                    _kb.Command.Execute(null);
                            }
                        }
                    }
                }
            }
        }

        protected override void OnDetaching() {
            AssociatedObject.PreviewKeyDown -= AssociatedObject_PreviewKeyDown;
        }

    }
}
