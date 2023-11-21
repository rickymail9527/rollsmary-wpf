using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranDtlTransferAllTranRt : BaseListRt {
        [DataMember]
        public long pTelebetTranDtlRID { get; set; }

    }
}
