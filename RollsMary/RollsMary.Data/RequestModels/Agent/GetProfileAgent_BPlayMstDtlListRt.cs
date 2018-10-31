using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_BPlayMstDtlListRt : BaseListRt {
        [DataMember]
        public string pLocGrp { get; set; }
    }
}
