using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptReqRoomFollowSummaryRt : BaseRt {
        [DataMember]
        public string pDeptCd { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

    }
}
