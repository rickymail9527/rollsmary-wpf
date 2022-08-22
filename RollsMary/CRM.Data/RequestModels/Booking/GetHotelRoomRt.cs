using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRoomRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}