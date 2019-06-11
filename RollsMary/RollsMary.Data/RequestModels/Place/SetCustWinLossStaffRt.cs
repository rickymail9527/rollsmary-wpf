using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetCustWinLossStaffRt : BaseListRt {
        [DataMember]
        public GetCustWinLossStaffResult pData { get; set; }
    }
}
