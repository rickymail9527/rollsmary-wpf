using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetOfflineOARt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
