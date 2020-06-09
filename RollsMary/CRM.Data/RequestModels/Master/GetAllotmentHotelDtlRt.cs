using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetAllotmentHotelDtlRt : BaseRt {
        [DataMember]
        public long pAllotmentHotelRID { get; set; }
    }
}