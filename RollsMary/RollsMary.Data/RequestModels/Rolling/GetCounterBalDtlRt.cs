using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCounterBalDtlRt : BaseListRt {

        [DataMember]
        public string wTranNo { get; set; }

        [DataMember]
        public string wItemCode { get; set; }

        [DataMember]
        public string wChipCode { get; set; }
    }
}