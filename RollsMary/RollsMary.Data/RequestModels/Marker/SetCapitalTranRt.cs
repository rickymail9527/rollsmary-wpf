using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetCapitalTranRt : BaseRt {

        [DataMember]
        public List<GetCapitalTranResult> pData { get; set; }
    }
}