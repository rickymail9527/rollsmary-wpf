using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetNameCardRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
