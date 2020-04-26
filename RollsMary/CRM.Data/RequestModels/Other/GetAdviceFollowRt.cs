using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetAdviceFollowRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
