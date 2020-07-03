using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetGift_ByGiftTypeRt : BaseListRt {
        [DataMember]
        public string pGiftType { get; set; }

    }
}
