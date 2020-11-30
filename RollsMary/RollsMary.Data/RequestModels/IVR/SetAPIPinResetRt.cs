using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class SetAPIPinResetRt : Share.Models.BaseRt {

        [DataMember]
        public string pGuid { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pReferrerProfileRid { get; set; }

        [DataMember]
        public string pLang { get; set; }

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
    }
}