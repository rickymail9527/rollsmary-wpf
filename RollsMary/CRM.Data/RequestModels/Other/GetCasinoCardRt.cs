using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetCasinoCardRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}
