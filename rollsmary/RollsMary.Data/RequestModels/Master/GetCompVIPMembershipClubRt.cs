using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    public class GetCompVIPMembershipClubRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
    }
}
