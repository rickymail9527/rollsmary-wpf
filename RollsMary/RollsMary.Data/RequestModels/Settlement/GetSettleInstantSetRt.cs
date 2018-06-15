using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleInstantSetRt : BaseListRt {

        [DataMember]
        public string pSettleType { get; set; }

        [DataMember]
        public string pItemCode { get; set; }
    }
}