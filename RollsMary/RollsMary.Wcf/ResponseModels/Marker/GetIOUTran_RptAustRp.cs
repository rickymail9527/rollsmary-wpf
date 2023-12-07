using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetIOUTran_RptAustRp : BaseRp {
        [DataMember]
        public GetIOUTran_RptAustResult m_result { get; set; }
    }
}