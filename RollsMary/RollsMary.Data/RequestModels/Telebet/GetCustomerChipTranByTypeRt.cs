using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetCustomerChipTranByTypeRt : BaseListRt {

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long pCustomerRowID { get; set; }

        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pFromCreateDate { get; set; }

        [DataMember]
        public DateTime? pToCreateDate { get; set; }

        [DataMember]
        public string pDepositor { get; set; }

        [DataMember]
        public string pTelbSMS { get; set; }
    }
}
