using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {

    public partial class GetCashTransferRefund_RefNoResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }

        private int _UI_RunID = 0;

        [DataMember]
        public int UI_RunID {
            get { return _UI_RunID; }
            set { _UI_RunID = value; }
        }

    }

    
}
