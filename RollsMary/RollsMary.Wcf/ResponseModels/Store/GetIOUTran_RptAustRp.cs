using RollsMary.Data.DataContext.StoreContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetIOUTran_RptAustRp : BaseRp {
        [DataMember]
        public GetIOUTran_RptAustResult m_result { get; set; }
    }
}