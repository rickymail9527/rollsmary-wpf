using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayDailyLstRt : BaseRt {
        [DataMember]
        public string pCalendarType { get; set; }

        [DataMember]
        public DateTime pBirthday { get; set; }

        [DataMember]
        public string pRegion { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
