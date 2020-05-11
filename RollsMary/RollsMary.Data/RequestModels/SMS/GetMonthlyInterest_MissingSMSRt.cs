using System;
using System.Runtime.Serialization;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetMonthlyInterest_MissingSMSRt : BaseSMSRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCageCName { get; set; }

        [DataMember]
        public string pCageEName { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string wShift { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}