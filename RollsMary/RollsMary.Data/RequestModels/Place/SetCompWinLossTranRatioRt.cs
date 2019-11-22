using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetCompWinLossTranRatioRt : BaseRt {
        [DataMember]
        public List<GetCompWinLossTranRatioResult> pData { get; set; }
    }
}
