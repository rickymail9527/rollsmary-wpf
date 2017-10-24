using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetCapitalTran_Store_RefNoRp : BaseListRp {

        [DataMember]
        public GetCapitalTran_Store_RefNoResult wLst { get; set; }
    }
}