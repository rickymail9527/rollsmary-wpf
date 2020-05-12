using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetCashTransferRefundExchangeRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}
