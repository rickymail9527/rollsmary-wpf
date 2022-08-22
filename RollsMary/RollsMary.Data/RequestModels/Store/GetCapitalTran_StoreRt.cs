using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetCapitalTran_StoreRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public char pType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public char pShowStoreOutstanding { get; set; }

        [DataMember]
        public int pDayIssueInterest { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pIOUTType { get; set; }

        [DataMember]
        public string pIOURefNo { get; set; }

        [DataMember]
        public string pDept { get; set; }

        [DataMember]
        public DateTime? pEstUnHoldDate { get; set; }
    }
}