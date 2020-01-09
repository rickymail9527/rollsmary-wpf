using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetKPIRoleCommSetRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public string pGroupID { get; set; }

        [DataMember]
        public long pTeamRid { get; set; }
    }
}
