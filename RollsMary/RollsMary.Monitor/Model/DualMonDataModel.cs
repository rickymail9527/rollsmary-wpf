using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Serialization;

namespace RollsMary.Monitor {
    public class DualMonDataModel : INotifyPropertyChanged {
        [XmlElement("wImgURL")]
        public string wImgURL { get; set; }

        [XmlElement("wMsgType")]
        public string wMsgType { get; set; }

        [XmlElement("wMsgInfo")]
        public string wMsgInfo { get; set; }

        [XmlElement("wRollsMaryForMoniterKey")]
        public string wRollsMaryForMoniterKey { get; set; }

        [XmlElement("wAgentCode")]
        private string _wAgentCode;
        public string wAgentCode {
            get { return _wAgentCode; }
            set {
                _wAgentCode = value;
                RaisePropertyChanged("wAgentCode");
            }
        }

        [XmlElement("wAgentCName")]
        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }

            set {
                _wAgentCName = value;
                RaisePropertyChanged("wAgentCName");
            }
        }

        [XmlElement("wType")]
        public string wType { get; set; }

        [XmlElement("wTranType")]
        public string wTranType { get; set; }

        [XmlElement("wCurDateTime")]
        public DateTime wCurDateTime { get; set; }

        [XmlElement("wAmount")]
        private decimal? _wAmount;
        public decimal? wAmount {
            get { return _wAmount; }
            set {
                if (_wAmount == null || !ReferenceEquals(_wAmount, value)) {
                    _wAmount = value;
                    RaisePropertyChanged("wAmount");
                }
            }
        }

        [XmlElement("wChipCode")]
        public string wChipCode { get; set; }

        [XmlElement("wCurrCode")]
        public string wCurrCode { get; set; }

        [XmlElement("wTotalAmount")]
        private decimal? _wTotalAmount;
        public decimal? wTotalAmount {
            get { return _wTotalAmount; }
            set {
                if (_wTotalAmount == null || !ReferenceEquals(_wTotalAmount, value)) {
                    _wTotalAmount = value;
                    RaisePropertyChanged("wTotalAmount");
                }
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void RaisePropertyChanged(string propertyName) {
            PropertyChangedEventHandler propertyChanged = PropertyChanged;
            if (propertyChanged != null)
                propertyChanged(this, new PropertyChangedEventArgs(propertyName));
        }
    }
}
