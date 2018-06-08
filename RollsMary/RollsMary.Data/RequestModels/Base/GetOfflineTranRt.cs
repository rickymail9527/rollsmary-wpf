using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetOfflineTranRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
