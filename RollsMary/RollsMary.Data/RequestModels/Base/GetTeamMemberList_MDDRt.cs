using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetTeamMemberList_MDDRt : BaseListRt {

        [DataMember]
        public long pUsrRID { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}