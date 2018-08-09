using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetSpecialIOUTran_SameRefNoRp : BaseListRp{
        [DataMember]
        public List<GetSpecialIOUTran_SameRefNoResult> wLst { get; set; }
    }
}