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
        public char wIsSkipNation {
            get {
                return _wIsSkipNation;
            }
            set { _wIsSkipNation = value; }
        }
    }
}