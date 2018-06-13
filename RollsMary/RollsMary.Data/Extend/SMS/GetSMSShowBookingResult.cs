using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetSMSShowBookingResult {        
        private string _wRegionAndClass;
        private string _wVenueName;
        private string _wClassName;
        private string _wShowDtStr;
        private string _wClassAndQty;
        private int _wTotalTicketQty;

        [DataMember]
        public string wRegionAndClass {
            get {
                return _wRegionAndClass;
            }
            set {
                _wRegionAndClass = value;
            }
        }

        [DataMember]
        public string wVenueName {
            get {
                return _wVenueName;
            }
            set {
                _wVenueName = value;
            }
        }

        [DataMember]
        public string wClassName {
            get {
                return _wClassName;
            }
            set {
                _wClassName = value;
            }
        }

        [DataMember]
        public string wShowDtStr {
            get {
                return _wShowDtStr;
            }
            set {
                _wShowDtStr = value;
            }
        }

        [DataMember]
        public string wClassAndQty {
            get {
                return _wClassAndQty;
            }
            set {
                _wClassAndQty = value;
            }
        }

        [DataMember]
        public int wTotalTicketQty {
            get {
                return _wTotalTicketQty;
            }
            set {
                _wTotalTicketQty = value;
            }
        }

    }
}