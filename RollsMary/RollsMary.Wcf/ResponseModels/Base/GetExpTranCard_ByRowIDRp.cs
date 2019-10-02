using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetExpTranCard_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetExpTranCard_ByRowIDResult wLst { get; set; }
    }
}