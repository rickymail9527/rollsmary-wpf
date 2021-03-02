using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentExistsRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pValue { get; set; }

        [DataMember]
        public long pRowId { get; set; }
    }
}