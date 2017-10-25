using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetTranLst_TelebetRt : BaseListRt {
        [DataMember]
        public string pCustCName { get; set; }
        [DataMember]
        public string pTelbCustomerID { get; set; }
        [DataMember]
        public string pLocation { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public long pSessionID { get; set; }
        [DataMember]
        public DateTime? pFmDate { get; set; }
        [DataMember]
        public DateTime? pToDate { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pSysStage { get; set; }
        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pShowWithDraw { get; set; }
    }
}
