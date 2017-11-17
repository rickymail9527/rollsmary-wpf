using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_CapitalTran_DtlRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public char? pType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pIOUType { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char? pShowStoreOutstanding { get; set; }

        [DataMember]
        public short? pDayIssueInterest { get; set; }

        [DataMember]
        public char? pIsInternal { get; set; }
    }
}