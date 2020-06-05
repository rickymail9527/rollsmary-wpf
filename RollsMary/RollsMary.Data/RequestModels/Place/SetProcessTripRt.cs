using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetProcessTripRt : BaseRt {

        [DataMember]
        public List<GetTripListResult> pLst { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }

    }
}
