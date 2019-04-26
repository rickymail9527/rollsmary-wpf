using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomActionLogByDeptRespRoomRidRt : BaseRt {
        [DataMember]
        public long pDeptRespRoomRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
