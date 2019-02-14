using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class PropsChipFundInRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long pRollTranRid { get; set; }

        [DataMember]
        public long pFundInTranRid { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public decimal pAmount { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }

        [DataMember]
        public string pIsEnableSCMv3 { get; set; }

    }
}
