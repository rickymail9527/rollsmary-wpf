using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Others.Model {
    public class RollingDailyDynamicModel : INotifyPropertyChanged {
          public Int64 RowID { get; set; }
        private string _wIsSelected;
        public string wIsSelected {
            get { return _wIsSelected; }
            set {
                if (!ReferenceEquals(_wIsSelected,value)) {
                    _wIsSelected = value;
                    OnPropertyChanged("wIsSelected");
                }   
            }
        }
        public string wAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
        public string wCName { get; set; }
        public string wTelSMS_Roll { get; set; }
        public string wTelNo { get; set; }
        public DateTime wCreateDate { get; set; }
        public string wAgentCode_Display { get; set; }
        public decimal wMthlyTotal { get; set; }
        public decimal wDailyTotal { get; set; }
        public DateTime wCutDate { get; set; }
        public List<CompanyRolling> wRolling { get; set; }

        //public event PropertyChangedEventHandler PropertyChanged;

        //public void NotifyPropertyChanged(string propertyName) {
        //    if (PropertyChanged != null) {
        //        PropertyChanged(this,
        //            new PropertyChangedEventArgs(propertyName));
        //    }
        //}
        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }

    public class CompanyRolling {
        public int wCompNo { get; set; }
        public string wCompCName { get; set; }
        public string wCurrCode { get; set; }
        public decimal wCompRolling { get; set; }
        public decimal wDailyTotal { get; set; }
        public decimal wMthlyTotal { get; set; }
    }
}
