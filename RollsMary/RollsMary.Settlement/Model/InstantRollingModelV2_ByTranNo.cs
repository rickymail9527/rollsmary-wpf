using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Settlement.Model {
    public class InstantRollingModelV2_ByTranNo : INotifyPropertyChanged {

        private bool _wConfirm = false;

        public bool wConfirm {
            get {
                return _wConfirm;
            }
            set {
                _wConfirm = value;
                OnPropertyChanged("wConfirm");
            }
        }

        public string wCompCName { get; set; }

        public int wCompNo { get; set; }

        public string wShowType_Display { get; set; }

        public string wATARefNo { get; set; }

        public string wCurrCode { get; set; }

        public string wSettleCurrCode { get; set; }

        public string wChipCode { get; set; }

        public string wPlayType { get; set; }

        public string wPlayTypeDesc { get; set; }

        public decimal w_TotalRoll { get; set; }

        public decimal wC_Roll { get; set; }

        public decimal wS_Roll { get; set; }

        public decimal wI_Roll { get; set; }

        public decimal wCI_Roll { get; set; }

        public decimal wMI_Roll { get; set; }

        public decimal wCommRate_C { get; set; }

        public decimal wCommRate_S { get; set; }

        public decimal wCommRate_I { get; set; }

        public decimal wCommRate_CI { get; set; }

        public decimal wCommRate_MI { get; set; }

        public decimal wDrinkRate_C { get; set; }

        public decimal wDrinkRate_S { get; set; }

        public decimal wDrinkRate_I { get; set; }

        public decimal wDrinkRate_CI { get; set; }

        public decimal wDrinkRate_MI { get; set; }

        public List<string> wRefNoLst { get; set; }

        public string wRtnStatus { get; set; }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
