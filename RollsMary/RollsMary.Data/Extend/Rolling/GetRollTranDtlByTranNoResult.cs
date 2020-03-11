using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetRollTranDtlByTranNoResult {
        private char _wPassShowTypeCheck = 'N';

        [DataMember]
        public char wPassShowTypeCheck {
            get {
                return _wPassShowTypeCheck;
            }
            set { _wPassShowTypeCheck = value; }
        }


        private char _wIsSkipNation = 'N';
        [DataMember]
        public char wIsSkipNation {
            get {
                return _wIsSkipNation;
            }
            set { _wIsSkipNation = value; }
        }

        private bool _wIsKeyType = false;
        [DataMember]
        public bool wIsKeyType {
            get {
                if (wSetType == "KEY")
                    _wIsKeyType = true;
                return _wIsKeyType;
            }
            set { _wIsKeyType = value; }
        }

        private bool _wIsEditTotal = false;
        [DataMember]
        public bool wIsEditTotal {
            get {
                return _wIsEditTotal;
            }
            set { _wIsEditTotal = value; }
        }

        private string _wRefTranNo = "";
        [DataMember]
        public string wRefTranNo {
            get {

                return _wRefTranNo;
            }
            set { _wRefTranNo = value; }
        }

        private string _wTranType = "";
        [DataMember]
        public string wTranType {
            get {

                return _wTranType;
            }
            set { _wTranType = value; }
        }

        private long? _wProgramCentreRID;
        [DataMember]
        public long? wProgramCentreRID {
            get {

                return _wProgramCentreRID;
            }
            set { _wProgramCentreRID = value; }
        }
    }
}