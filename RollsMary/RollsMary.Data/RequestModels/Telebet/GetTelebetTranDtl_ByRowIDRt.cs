using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtl_ByRowIDRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
