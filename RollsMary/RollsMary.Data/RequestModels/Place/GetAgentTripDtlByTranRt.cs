using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetAgentTripDtlByTranRt : BaseListRt {
        [DataMember]
        public string pTranNo { get; set; }
        [DataMember]
        public long? pCustWinLossTranRowID { get; set; }
    }
}
