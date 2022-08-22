using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetTelbCustWinLossTranRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pUpLvlCustomerRid { get; set; }

        [DataMember]
        public string pTelbCustomerID { get; set; }

        [DataMember]
        public string pFundType { get; set; }

        [DataMember]
        public string pFundActionType { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pPlatform { get; set; }
    }
}
