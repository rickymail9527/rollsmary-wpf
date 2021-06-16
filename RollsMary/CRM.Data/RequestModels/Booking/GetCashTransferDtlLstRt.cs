using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferDtlLstRt : BaseListRt {
        [DataMember]
        public long? pCashTransferRid { get; set; }

        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
