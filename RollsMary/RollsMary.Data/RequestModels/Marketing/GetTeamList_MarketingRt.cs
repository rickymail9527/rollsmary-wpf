using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTeamList_MarketingRt : BaseListRt {
        [DataMember]
        public string pTeamName { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

        [DataMember]
        public string pDeptCode { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public string pStatus { get; set; }
    }
}
