using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollTranDtl_ByGuidRt : BaseListRt {

        [DataMember]
        public string pGuid { get; set; }
    }
}
