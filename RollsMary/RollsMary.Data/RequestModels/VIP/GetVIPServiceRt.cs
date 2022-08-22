using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPServiceRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }


    }
}
