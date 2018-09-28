using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetSpaListRt : BaseRt {
        [DataMember]
        public string pStatus { get; set; }
    }
}
