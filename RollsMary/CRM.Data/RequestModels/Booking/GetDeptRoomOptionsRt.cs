using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRoomOptionsRt : BaseRt {
        [DataMember]
        public string pLangCd { get; set; }
    }
}
