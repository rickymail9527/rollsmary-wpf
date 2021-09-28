using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class SetAgentMDRp : BaseListRp {
        [DataMember]
        public SetAgentMDResult wResult { get; set; }
    }
}