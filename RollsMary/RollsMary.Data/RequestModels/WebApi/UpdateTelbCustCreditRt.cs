using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class UpdateTelbCustCreditRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pTelbCustRid { get; set; }

        [DataMember]
        public decimal? pCreditAmt { get; set; }
    }
}