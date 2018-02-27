using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetHotelRequestByRid_ShareRt : BaseRt {
        [DataMember]
        public long pRowId { get; set; }
    }
}
