
using GalaSoft.MvvmLight;
using System.Collections.Generic;
using System.Runtime.CompilerServices;

namespace RollsMary.Share.IM.ViewModel {
    public abstract class MvvmObserver : ViewModelBase {
        protected virtual bool NotifyPropertyChanged([CallerMemberName] string propertyname = null) {
            if (!string.IsNullOrWhiteSpace(propertyname)) {
                this.RaisePropertyChanged(propertyname);
                return true;
            } else {
                return false;
            }
        }

        protected virtual bool SetValue<T>(ref T oldValue, T newValue, bool isBroadcast = true, [CallerMemberName] string propertyname = null) {
            if (EqualityComparer<T>.Default.Equals(oldValue, newValue))
                return false;

            oldValue = newValue;

            if (isBroadcast)
                this.NotifyPropertyChanged(propertyname);

            return true;
        }
    }
}
