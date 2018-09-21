using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class SetUserEnquiryLogRt : BaseRt {

        [DataMember]
        public List<Share.Models.UserEnquiryLogModel> pLst { get; set; }
    }
}