using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetHotelRequestDtlByRidRt : BaseRt {
        [DataMember]
        public long pRowId { get; set; }
    }
}
