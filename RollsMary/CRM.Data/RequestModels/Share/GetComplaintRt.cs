using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetComplaintRt : BaseRt {
        [DataMember]
        public long pComplaintRid { get; set; }
    }
}
