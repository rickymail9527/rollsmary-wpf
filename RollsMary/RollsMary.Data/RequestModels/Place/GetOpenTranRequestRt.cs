using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetOpenTranRequestRt : BaseRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
