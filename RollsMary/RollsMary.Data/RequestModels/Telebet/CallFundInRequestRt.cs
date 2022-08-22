using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class CallFundInRequestRt : BaseRt {
        [DataMember]
        public long pCustomerRID { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pDialCd { get; set; }

        [DataMember]
        public string pPhoneNo { get; set; }

        [DataMember]
        public bool pIsVoiceBetting { get; set; }

        [DataMember]
        public decimal pRollingChip { get; set; }
    }
}
