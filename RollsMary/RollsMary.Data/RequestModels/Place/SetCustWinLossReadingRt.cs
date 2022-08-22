using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.PlaceContext;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetCustWinLossReadingRt : BaseRt {
        [DataMember]
        public List<GetCustWinLossReadingResult> pLst { get; set; }
    }
}
