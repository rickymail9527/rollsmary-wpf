using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranFundInRequestByRowIDRt : BaseListRt {
        [DataMember]
        public long pTelebetTranDtlRowID { get; set; }
    }
}
