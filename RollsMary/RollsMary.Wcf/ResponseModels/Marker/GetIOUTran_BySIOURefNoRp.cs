using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_BySIOURefNoRp : BaseListRp{
        [DataMember]
        public List<GetIOUTran_BySIOURefNoResult> wLst { get; set; }
    }
}