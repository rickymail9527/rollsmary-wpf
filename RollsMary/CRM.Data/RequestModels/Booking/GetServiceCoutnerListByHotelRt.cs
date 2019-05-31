using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetServiceCoutnerListByHotelRt : BaseRt {

        [DataMember]
        public string pHotelCodes { get; set; }
    }
}