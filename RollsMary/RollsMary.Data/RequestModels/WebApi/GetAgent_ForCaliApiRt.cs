using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgent_ForCaliApiRt : BaseListRt {

        [DataMember]
        public string pSunAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public long? pImportRid { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pAgentCodeMap { get; set; }
    }
}