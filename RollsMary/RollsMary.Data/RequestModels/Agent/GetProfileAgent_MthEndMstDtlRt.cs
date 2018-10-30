using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndMstDtlRt : BaseListRt {

        [DataMember]
        public string pSetType { get; set; }

        [DataMember]
        public string pLocGrp { get; set; }
    }
}
