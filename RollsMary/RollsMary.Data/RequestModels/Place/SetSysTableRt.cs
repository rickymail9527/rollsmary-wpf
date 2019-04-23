using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetSysTableRt : BaseRt {
        [DataMember]
        public List<GetSysTable_ByItemCode_PlaceResult> pData { get; set; }
    }
}
