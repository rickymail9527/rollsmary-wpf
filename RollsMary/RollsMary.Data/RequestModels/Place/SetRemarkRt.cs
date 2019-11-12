using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetRemarkRt : BaseListRt {

        [DataMember]
        public List<GetRemark_PLACEResult> pLst { get; set; }
    }
}