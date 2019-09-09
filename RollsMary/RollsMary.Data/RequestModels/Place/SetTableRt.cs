using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetTableRt : OnlyBaseRt {
        [DataMember]
        public List<GetTable_ByRowIdResult> pData { get; set; }
    }
}
