using RollsMary.Data.DataContext.PlaceContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetTableTranRt : BaseRt {

        [DataMember]
        public List<GetTableDtl_ByRowIdResult> pData { get; set; }
    }
}