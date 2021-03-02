using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetFinanceAppsAgentTelLockRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string @pType { get; set; }

        [DataMember]
        public int pPageNum { get; set; }

        [DataMember]
        public int pPageSize { get; set; }



    }
}