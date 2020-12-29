using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranByRowIDRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
