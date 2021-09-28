using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Expense {

    [DataContract]
    public class GetExpTranCardRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pExpCode { get; set; }

        [DataMember]
        public string pExpCategory { get; set; }

        [DataMember]
        public string pPrtGrp { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pVoucherNo { get; set; }

        [DataMember]
        public string pRoomNo { get; set; }

        [DataMember]
        public string pExpGroup { get; set; }

        [DataMember]
        public string pExpSite { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pCardNo { get; set; }
    }
}