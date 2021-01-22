using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentRemarkHistoryListRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pUserRid { get; set; }
        [DataMember]
        public int? pCompNo { get; set; }
        [DataMember]
        public string pForFunc { get; set; }
        [DataMember]
        public string pLocation { get; set; }


    }
}
