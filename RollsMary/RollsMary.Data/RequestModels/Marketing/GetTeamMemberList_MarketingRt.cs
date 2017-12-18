using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetTeamMemberList_MarketingRt : BaseListRt {
        [DataMember]
        public long pTeamRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

    }
}
