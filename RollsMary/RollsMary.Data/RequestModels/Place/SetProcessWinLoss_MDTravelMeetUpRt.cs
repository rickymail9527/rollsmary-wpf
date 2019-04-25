using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetProcessWinLoss_MDTravelMeetUpRt : BaseRt {
        [DataMember]
        public List<MDTravelMeetUpModel> pLst { get; set; }

    }
}
