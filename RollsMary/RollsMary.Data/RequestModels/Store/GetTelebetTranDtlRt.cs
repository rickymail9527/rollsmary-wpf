using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class GetTelebetTranDtlRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public long pTelebetTranRid { get; set; }
    }
}