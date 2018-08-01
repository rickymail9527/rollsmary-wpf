using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.PlaceContext {

    public partial class GetRollTranInForPlaceByCageResult {
        private bool __wIsCustomerExist = false;
        [DataMember]
        public bool wIsCustomerExist {
            get { return __wIsCustomerExist; }
            set { __wIsCustomerExist = value; }
        }

        private bool __wIsNewRecord = false;
        [DataMember]
        public bool wIsNewRecord {
            get { return __wIsNewRecord; }
            set { __wIsNewRecord = value; }
        }

        private bool __wIsCapital = false;
        [DataMember]
        public bool wIsCapital {
            get { return __wIsCapital; }
            set { __wIsCapital = value; }
        }
    }
}