using System;
using System.Runtime.Serialization;

namespace RollsMary.Models.RollsMaryService {

    public partial class spqOperateCompListByFiltersResult : object, System.Runtime.Serialization.IExtensibleDataObject, System.ComponentModel.INotifyPropertyChanged {
        private bool _isSelected = false;

        [DataMember]
        public bool wIsSelected {
            get {
                return _isSelected;
            }
            set {
                if ((this.RowIDField.Equals(value) != true)) {
                    _isSelected = value;
                    RaisePropertyChanged("wIsSelected");
                }
            }
        }
    }

    public partial class spqOperateTranDtlListResult : Object, System.Runtime.Serialization.IExtensibleDataObject, System.ComponentModel.INotifyPropertyChanged {
        private bool _wIsAllowContinue = false;

        [DataMember]
        public bool wIsAllowContinue {
            get {
                return wLastSeqNo == wSeqNo && wStatusOperate == "10" && String.IsNullOrEmpty(wRefNoOutside);
            }
            set {
                _wIsAllowContinue = value;
            }
        }
    }
}