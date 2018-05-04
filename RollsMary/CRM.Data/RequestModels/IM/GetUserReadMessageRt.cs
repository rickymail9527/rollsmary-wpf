using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetUserReadMessageRt : BaseRt {
        [DataMember]
        public long pUserRid { get; set; }

        [DataMember]
        public long pRequestRid { get; set; }

    }
}
