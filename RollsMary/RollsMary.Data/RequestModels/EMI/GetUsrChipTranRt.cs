using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {

    [DataContract]
    public class GetUsrChipTranRt : BaseListRt {

        [DataMember]
        public long pUsrRid { get; set; }

        [DataMember]
        public string pUsrCName { get; set; }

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
        public string pIsInternal { get; set; }

        [DataMember]
        public string pIsForeignGrp { get; set; }
    }
}