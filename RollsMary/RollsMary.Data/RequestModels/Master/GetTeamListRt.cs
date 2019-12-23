using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetTeamListRt : BaseListRt {
        [DataMember]
        public string pTeamName { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public string pDeptName { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}
