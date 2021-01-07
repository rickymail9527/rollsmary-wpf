using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetOpenTranRequestDtlLstRt : BaseListRt {
        [DataMember]
        public long? pRequestRid { get; set; }
    }
}
