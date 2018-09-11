using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetUsrFilterRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

    }
}

