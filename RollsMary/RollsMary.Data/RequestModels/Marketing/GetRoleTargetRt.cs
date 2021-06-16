using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetRoleTargetRt : BaseListRt {
        [DataMember]
        public long pDeptRid { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public string pGroupID { get; set; }
    }
}
