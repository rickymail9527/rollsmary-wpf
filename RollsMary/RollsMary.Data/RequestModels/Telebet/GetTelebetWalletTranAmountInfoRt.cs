using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranAmountInfoRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public decimal? pRatio { get; set; }
    }
}
