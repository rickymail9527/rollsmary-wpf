using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetOpenTranRequestRt : BaseListRt {
        [DataMember]
        public List<GetOpenTranRequestResult> pLst { get; set; }
    }
}
