using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetChipTranRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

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
        public char pType { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pDepositor { get; set; }

        [DataMember]
        public string pIsInternal { get; set; }

        [DataMember]
        public string pIsForeignGrp { get; set; }

        [DataMember]
        public string pIsShowBPlay_B { get; set; }

        [DataMember]
        public string pIsSysTran { get; set; }
    }
}