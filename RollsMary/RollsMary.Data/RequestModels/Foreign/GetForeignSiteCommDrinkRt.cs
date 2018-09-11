using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class GetForeignSiteCommDrinkRt : BaseRt {

        [DataMember]
        public string pGameSiteCode { get; set; }

        [DataMember]
        public decimal pCapitalAmt { get; set; }

        [DataMember]
        public decimal pRolling { get; set; }

        [DataMember]
        public decimal pWinLoss { get; set; }

        [DataMember]
        public int pCreditDay { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pForeignTranRefNo { get; set; }
    }
}