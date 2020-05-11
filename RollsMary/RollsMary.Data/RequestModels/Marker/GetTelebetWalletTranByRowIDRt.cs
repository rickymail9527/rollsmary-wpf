using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetTelebetWalletTranByRowIDRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
