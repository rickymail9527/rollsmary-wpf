using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentByLineGrpRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long? pUserRid { get; set; }

        [DataMember]
        public long? pFromIPadUserRid { get; set; }
    }
}