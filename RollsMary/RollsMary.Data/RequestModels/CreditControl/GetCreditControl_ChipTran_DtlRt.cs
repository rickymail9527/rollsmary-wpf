using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_ChipTran_DtlRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCode { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public char? pType { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public char? pIsInternal { get; set; }
    }
}