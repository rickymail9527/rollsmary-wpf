using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetIOUPenaltyRtnRt : BaseListRt {

        [DataMember]
        public long? pPenaltyRID { get; set; }
    }
}