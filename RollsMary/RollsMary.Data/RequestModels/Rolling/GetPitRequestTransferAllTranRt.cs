using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetPitRequestTransferAllTranRt : BaseListRt {

        [DataMember]
        public long? pPitTranRequestRID { get; set; }
    }
}
