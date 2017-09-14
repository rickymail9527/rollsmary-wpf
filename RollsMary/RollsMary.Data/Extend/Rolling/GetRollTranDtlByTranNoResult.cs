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
    }
}