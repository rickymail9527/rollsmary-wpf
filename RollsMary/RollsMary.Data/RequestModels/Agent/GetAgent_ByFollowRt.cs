using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgent_ByFollowRt : BaseListRt {

        //[DataMember]
        //public long? RowID { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pSubsidiary { get; set; }
    }
}