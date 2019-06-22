using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayGiftLstRt : BaseRt {
        [DataMember]
        public long pBirthdayRid { get; set; }

        [DataMember]
        public DateTime pBirthday { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}