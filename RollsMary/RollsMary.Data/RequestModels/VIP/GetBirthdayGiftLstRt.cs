using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class GetBirthdayGiftLstRt : BaseRt {
        [DataMember]
        public long pBirthdayRid { get; set; }

        [DataMember]
        public long pVIPPersonRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}