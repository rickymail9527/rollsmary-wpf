using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetTeamMemberLst_ByUsrRt : BaseListRt {
        [DataMember]
        public long pUsrRID { get; set; }

        [DataMember]
        public long pDeptRID { get; set; }

    }
}
