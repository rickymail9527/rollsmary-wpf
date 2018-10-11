using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionCashTransferRp : BaseRp {
        [DataMember]
        public long wCashTransferRid { get; set; }

        [DataMember]
        public string wTransferGUID { get; set; }
    }
}