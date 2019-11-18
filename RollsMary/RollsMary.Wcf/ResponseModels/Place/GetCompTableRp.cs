using RollsMary.Data.DataContext.PlaceContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetCompTableRp : BaseListRp {

        [DataMember]
        public List<GetCompTableResult> wLst { get; set; }
    }
}