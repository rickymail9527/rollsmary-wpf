using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetPlaceNotifyTranRt : BaseListRt {
        [DataMember]
        public GetPlaceNotifyTranLstResult pData { get; set; }
    }
}
