using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndMstDtlListRt : BaseListRt {

        [DataMember]
        public string pSetType { get; set; }

        [DataMember]
        public string pLocGrp { get; set; }
    }
}