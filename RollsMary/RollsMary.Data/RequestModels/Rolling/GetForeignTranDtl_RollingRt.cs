using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetForeignTranDtl_RollingRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pForeignTourNo { get; set; }
    }
}