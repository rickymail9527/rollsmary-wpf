using RollsMary.VIP.VIPService;
using System.Collections.Generic;

namespace RollsMary.VIP.Model.Extend {
    public class RegionInTouchModel {

        public string wCode { get; set; }

        public string wTitle { get; set; }


        public List<GetRollTranInTouchLstResult> GetRollTranInTouchLst { get; set; }

        // public bool IsShowDetail { get; set; }

        public bool _IsShowDetail;
        public bool IsShowDetail {
            get { return _IsShowDetail; }
            set { _IsShowDetail = value; RaisePropertyChanged("IsShowDetail"); }
        }


        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;
        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }

    }
}
