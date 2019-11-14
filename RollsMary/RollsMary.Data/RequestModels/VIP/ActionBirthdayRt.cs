using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    [DataContract]
    public class ActionBirthdayRt : BaseRt {
        [DataMember]
        public List<GetBirthdayResult> pBirthdayLst { get; set; }

        [DataMember]
        public List<GetBirthdayGiftResult> pBirthdayGiftLst { get; set; }

        [DataMember]
        public List<GetDocumentForVIPResult> pBirthdayGiftImgLst { get; set; }
    }
}