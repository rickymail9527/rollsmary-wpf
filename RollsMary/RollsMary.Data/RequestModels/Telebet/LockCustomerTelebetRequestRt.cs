using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class LockCustomerTelebetRequestRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pTelebetRid { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
        [DataMember]
        public long? pReservedBy { get; set; }
    }
}
