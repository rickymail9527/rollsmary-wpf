using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetWalletTranListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pTranType { get; set; }
        [DataMember]
        public string pActionType { get; set; }
        [DataMember]
        public string pStoreType { get; set; }
        [DataMember]
        public string pCapitalType { get; set; }
        [DataMember]
        public string pSysStatus { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }

        //過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518 
        [DataMember]
        public decimal pRatio { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public DateTime? pBeginDt { get; set; }
        [DataMember]
        public DateTime? pEndDt { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
