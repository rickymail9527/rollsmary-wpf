using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallFundInReadyFastStartRt : BaseRt {
        [DataMember]
        public string pTelbCustId { get; set; }

        [DataMember]
        public long pRollTranID { get; set; }

        [DataMember]
        public char pRtnStatus { get; set; }

        [DataMember]
        public decimal pRolling { get; set; }

        [DataMember]
        public long pRequestID { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }
}
