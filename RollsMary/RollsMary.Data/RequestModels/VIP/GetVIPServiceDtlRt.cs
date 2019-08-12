using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPServiceDtlRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
        [DataMember]
        public long pVIPServiceRid { get; set; }
        [DataMember]
        public char? pStatus { get; set; }
    }



}
