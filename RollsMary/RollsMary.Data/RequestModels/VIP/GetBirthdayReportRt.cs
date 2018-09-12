using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayReportRt : BaseRt {
        [DataMember]
        public string pReportName { get; set; }

        [DataMember]
        public DateTime pBirthdayMonth { get; set; }

        [DataMember]
        public string pDeptFollow { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
