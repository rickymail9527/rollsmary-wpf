using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {
    public class GetTeamTargetSetRt : BaseListRt {
        [DataMember]
        public string pTeamName { get; set; }
        [DataMember]
        public long pDeptRid { get; set; }
        [DataMember]
        public string pDeptCode { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}
