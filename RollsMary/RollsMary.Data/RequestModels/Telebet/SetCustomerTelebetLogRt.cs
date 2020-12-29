using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetCustomerTelebetLogRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pTelebetRid { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }



    }
}
