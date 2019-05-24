using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetAdjustRollingRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public char? pShift { get; set; }

        [DataMember]
        public decimal pRollingAmt { get; set; }

        [DataMember]
        public long pAdmissionID { get; set; }

        [DataMember]
        public string pChipCode { get; set; }
    }
}
