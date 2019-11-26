using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetComplaintForShareRt : BaseRt {
        [DataMember]
        public long pComplaintRid { get; set; }
    }
}
