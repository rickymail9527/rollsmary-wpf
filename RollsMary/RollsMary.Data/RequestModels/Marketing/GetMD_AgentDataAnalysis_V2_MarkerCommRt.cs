using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetMD_AgentDataAnalysis_V2_MarkerCommRt : BaseListRt {
        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public long pTeamRID { get; set; }

    }
}
