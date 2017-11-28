using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {

    [DataContract]
    public class GetUsrDepositWithdrawRequestRt : BaseListRt {

        [DataMember]
        public string pUsrCName { get; set; }

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public char pIsVoid { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public char pSelectionMode { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}