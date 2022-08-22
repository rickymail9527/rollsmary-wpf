using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetAgentIOUContractNoListRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pAction { get; set; }
    }
}