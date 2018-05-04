using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetAgent_ByKeyRp : BaseRp {

        [DataMember]
        public GetAgent_ByKeyResult wResult { get; set; }
    }
}