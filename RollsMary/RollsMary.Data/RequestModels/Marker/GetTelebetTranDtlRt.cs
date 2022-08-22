using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetTelebetTranDtlRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public long pTelebetTranRid { get; set; }
    }
}