using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using System;
using System.Threading;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {


        public override void Cleanup() {
            base.Cleanup();
            Variable.TypeKeyIsBusyDict.Remove(TypeKey);
            Dispose();
        }

        public void Dispose() {

            //try {
            //    foreach (var item in this.GetType().GetProperties()) {
            //        var _value = item.GetValue(this, null);

            //        if (_value != null) {
            //            if (_value.GetType().IsGenericType) {
            //                if (_value.GetType().GetGenericTypeDefinition().FullName.Contains("ObservableCollection")) {

            //                    item.SetValue(this, null);
            //                }
            //            }

            //            var _parent = _value.GetType().BaseType.Name;
            //            if (_parent == "ViewModelBase") {
            //                ((ViewModelBase)_value).Cleanup();
            //                _value = null;
            //            }
            //        }
            //    }
            //} catch (Exception ex) {

            //    ex.ToString();
            //}


            Dispose(true);
            GC.SuppressFinalize(this);
        }

        public virtual void Dispose(bool disposing) {
            if (IsPopup) {
                if (this.ParentWindow != null) {
                    System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal,
                        (ThreadStart)delegate () {
                            ((ViewModelBase)this.ParentWindow.DataContext).Cleanup();
                            Messenger.Default.Unregister(this);
                        }
                    );
                }
                Messenger.Default.Send(new RemoveDynamicTypeMessage() { pTypeKey = TypeKey, pIsPopup = true });
            }
            Messenger.Default.Unregister(this);
        }



    }
}