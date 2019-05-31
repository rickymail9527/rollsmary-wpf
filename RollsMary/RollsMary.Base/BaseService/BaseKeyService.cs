using System;
using System.Threading;
using System.Windows;
using System.Windows.Input;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        public virtual void MoveNext(object param) {
            MoveNext();
        }

        public virtual void MoveNext() {
            Application.Current.Dispatcher.Invoke(DispatcherPriority.Normal,
                    (ThreadStart)delegate () {
                        UIElement elementWithFocus = Keyboard.FocusedElement as UIElement;
                        if (elementWithFocus != null) {
                            elementWithFocus.MoveFocus(new TraversalRequest(FocusNavigationDirection.Next));
                        }
                    }
            );
        }
    }
}