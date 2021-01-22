using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetBFTran_ByGuidRt : BaseListRt {
        [DataMember]
        public string pGuid { get; set; }
    }
}
