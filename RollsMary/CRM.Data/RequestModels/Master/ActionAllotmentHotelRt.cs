using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionAllotmentHotelRt : BaseRt {
        [DataMember]
        public ActionAllotHotelResult pResult { get; set; }       
    }
}