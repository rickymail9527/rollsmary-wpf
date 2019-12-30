using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetChipTran_RowIDRp : BaseListRp {

        [DataMember]
        public GetChipTran_RowIDResult wLst { get; set; }
    }
}