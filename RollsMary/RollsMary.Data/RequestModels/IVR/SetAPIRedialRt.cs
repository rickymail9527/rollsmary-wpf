using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class SetAPIRedialRt : Share.Models.BaseRt {
        [DataMember]
        public string pOldGuid { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pReferrerProfileRid { get; set; }

        [DataMember]
        public string pTelExt_In { get; set; }

        [DataMember]
        public string pTelExt_Out { get; set; }

        [DataMember]
        public string pCountryCode { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pAppCode { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }
    }
}